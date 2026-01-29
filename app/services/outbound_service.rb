class OutboundService
  class << self
    # 재고 할당 (출고 예정 수량 예약)
    def allocate(outbound)
      return { success: false, error: '이미 할당된 출고입니다.' } if outbound.status != 'received'

      ActiveRecord::Base.transaction do
        outbound.outbound_lines.each do |line|
          # FIFO 방식으로 재고 할당
          remaining_qty = line.ordered_quantity
          inventories = Inventory.where(item_id: line.item_id, status: :available)
                                .where('quantity - allocated_quantity > 0')
                                .order(created_at: :asc)

          inventories.each do |inventory|
            break if remaining_qty <= 0

            available_qty = inventory.quantity - inventory.allocated_quantity
            allocate_qty = [available_qty, remaining_qty].min

            inventory.with_lock do
              inventory.allocated_quantity += allocate_qty
              inventory.save!
            end

            # 출고 라인에 로케이션 정보와 할당 수량 저장
            line.location_id ||= inventory.location_id
            line.allocated_quantity ||= 0
            line.allocated_quantity += allocate_qty
            remaining_qty -= allocate_qty
          end

          if remaining_qty > 0
            raise StandardError, "품목 #{line.item.item_code}의 재고가 부족합니다."
          end

          # 라인 상태를 allocated로 변경
          line.status = :allocated
          line.save!
        end

        outbound.status = :allocated
        outbound.save!
      end

      { success: true, outbound: outbound }
    rescue StandardError => e
      { success: false, error: e.message }
    end

    # 피킹 처리
    def pick(outbound, pick_params)
      return { success: false, error: '할당되지 않은 출고입니다.' } unless ['allocated', 'picking'].include?(outbound.status)

      line_id = pick_params[:line_id]
      location_id = pick_params[:location_id]
      item_id = pick_params[:item_id]
      quantity = pick_params[:quantity].to_i

      line = outbound.outbound_lines.find(line_id)

      # 바코드 검증
      if line.location_id != location_id.to_i
        return { success: false, error: '로케이션이 일치하지 않습니다.' }
      end

      if line.item_id != item_id.to_i
        return { success: false, error: '품목이 일치하지 않습니다.' }
      end

      ActiveRecord::Base.transaction do
        line.picked_quantity ||= 0
        line.picked_quantity += quantity
        line.save!

        # 피킹 시작 시 상태를 'picking'으로 변경
        if outbound.status == 'allocated'
          outbound.status = :picking
          outbound.save!
        end

        # 모든 라인이 피킹 완료되었는지 확인
        if outbound.outbound_lines.all? { |l| l.picked_quantity >= l.ordered_quantity }
          outbound.status = :picked
          outbound.save!
        end
      end

      { success: true, line: line, outbound: outbound }
    rescue => e
      { success: false, error: e.message }
    end

    # 포장 처리
    def pack(outbound, pack_params = {})
      return { success: false, error: '피킹되지 않은 출고입니다.' } unless ['picked', 'packing'].include?(outbound.status)

      ActiveRecord::Base.transaction do
        # 포장 정보 저장
        outbound.tracking_number = pack_params[:tracking_number] if pack_params[:tracking_number].present?
        outbound.carrier = pack_params[:carrier] if pack_params[:carrier].present?

        # 포장 메모를 notes에 추가
        if pack_params[:packing_notes].present?
          outbound.notes = [outbound.notes, "포장 정보: #{pack_params[:packing_notes]}"].compact.join("\n")
        end

        outbound.status = :packed
        outbound.save!
      end

      { success: true, outbound: outbound }
    rescue => e
      { success: false, error: e.message }
    end

    # 출하 처리 (재고 최종 차감)
    def ship(outbound, ship_params)
      return { success: false, error: '포장되지 않은 출고입니다.' } unless outbound.status == 'packed'

      ActiveRecord::Base.transaction do
        outbound.outbound_lines.each do |line|
          inventory = Inventory.find_by(item_id: line.item_id, location_id: line.location_id)

          if inventory.nil?
            raise ActiveRecord::Rollback, "재고를 찾을 수 없습니다."
          end

          inventory.with_lock do
            # allocated_quantity 차감 및 실제 재고 차감
            inventory.allocated_quantity -= line.picked_quantity
            inventory.quantity -= line.picked_quantity

            if inventory.quantity < 0 || inventory.allocated_quantity < 0
              raise ActiveRecord::Rollback, "재고가 부족합니다."
            end

            inventory.save!
          end
        end

        outbound.carrier = ship_params[:carrier]
        outbound.tracking_number = ship_params[:tracking_number]
        outbound.status = :shipped
        outbound.shipped_date = Date.current
        outbound.save!
      end

      { success: true, outbound: outbound }
    rescue => e
      { success: false, error: e.message }
    end
  end
end
