class InboundService
  class << self
    # 입고 예정 생성
    def create_inbound(params, user)
      ActiveRecord::Base.transaction do
        inbound = Inbound.new(
          partner_id: params[:partner_id],
          expected_date: params[:expected_date],
          notes: params[:notes],
          created_by: user,
          updated_by: user
        )

        unless inbound.save
          return { success: false, errors: inbound.errors.full_messages }
        end

        # 라인 생성
        params[:lines]&.each_with_index do |line_params, index|
          line = inbound.inbound_lines.build(
            line_number: index + 1,
            item_id: line_params[:item_id],
            expected_quantity: line_params[:expected_quantity],
            lot_number: line_params[:lot_number],
            expiry_date: line_params[:expiry_date],
            received_quantity: 0,
            defect_quantity: 0
          )

          unless line.save
            raise ActiveRecord::Rollback
            return { success: false, errors: line.errors.full_messages }
          end
        end

        { success: true, inbound: inbound }
      end
    rescue ActiveRecord::RecordInvalid => e
      { success: false, errors: [e.message] }
    end

    # 입고 검수 처리
    def receive(inbound, params, user)
      return { success: false, errors: ['이미 완료된 입고입니다.'] } if inbound.completed?
      return { success: false, errors: ['취소된 입고입니다.'] } if inbound.cancelled?

      ActiveRecord::Base.transaction do
        params[:lines]&.each do |line_params|
          line = inbound.inbound_lines.find(line_params[:id])

          # 수량 업데이트
          line.received_quantity = line_params[:received_quantity]
          line.defect_quantity = line_params[:defect_quantity] || 0

          # 상태 결정: 예정수량을 모두 받았으면 putaway, 아니면 receiving
          line.status = if line.received_quantity >= line.expected_quantity
                         :putaway
                       else
                         :receiving
                       end

          line.save!
        end

        inbound.update!(status: :receiving, updated_by: user) unless inbound.receiving?

        { success: true, inbound: inbound.reload }
      end
    rescue ActiveRecord::RecordInvalid => e
      { success: false, errors: [e.message] }
    rescue ActiveRecord::RecordNotFound => e
      { success: false, errors: ['라인을 찾을 수 없습니다.'] }
    end

    # 적치 처리
    def putaway(inbound, params, user)
      return { success: false, errors: ['입고 검수가 완료되지 않았습니다.'] } unless inbound.receiving?

      ActiveRecord::Base.transaction do
        params[:lines]&.each do |line_params|
          line = inbound.inbound_lines.find(line_params[:id])
          location = Location.find(line_params[:location_id])
          quantity = line_params[:quantity] || line.received_quantity
          lot_number = line_params[:lot_number] || line.lot_number

          # 재고 업데이트 또는 생성
          inventory = Inventory.find_or_initialize_by(
            item_id: line.item_id,
            location_id: location.id,
            lot_number: lot_number
          )

          if inventory.new_record?
            inventory.quantity = quantity
            inventory.allocated_quantity = 0
            inventory.status = :available
          else
            inventory.quantity += quantity
          end

          inventory.save!

          # 라인 업데이트
          line.update!(
            location_id: location.id,
            status: :completed
          )
        end

        # 모든 라인이 완료되었는지 확인
        if inbound.inbound_lines.all?(&:completed?)
          inbound.update!(status: :completed, received_date: Time.current, updated_by: user)
        end

        { success: true, inbound: inbound.reload }
      end
    rescue ActiveRecord::RecordInvalid => e
      { success: false, errors: [e.message] }
    rescue ActiveRecord::RecordNotFound => e
      { success: false, errors: ['라인 또는 로케이션을 찾을 수 없습니다.'] }
    end

    # 입고 완료 처리
    def complete(inbound, user)
      return { success: false, errors: ['이미 완료된 입고입니다.'] } if inbound.completed?

      # 미완료 라인 확인
      pending_lines = inbound.inbound_lines.where.not(status: :completed)
      if pending_lines.exists?
        return { success: false, errors: ['미완료된 라인이 있습니다.'] }
      end

      inbound.update!(
        status: :completed,
        received_date: Time.current,
        updated_by: user
      )

      { success: true, inbound: inbound }
    rescue ActiveRecord::RecordInvalid => e
      { success: false, errors: [e.message] }
    end

    # 입고 취소
    def cancel(inbound, reason, user)
      return { success: false, errors: ['완료된 입고는 취소할 수 없습니다.'] } if inbound.completed?

      # 적치된 재고 확인
      completed_lines = inbound.inbound_lines.where(status: :completed)
      if completed_lines.exists?
        return { success: false, errors: ['이미 적치된 재고가 있어 취소할 수 없습니다.'] }
      end

      ActiveRecord::Base.transaction do
        inbound.inbound_lines.update_all(status: :cancelled)
        inbound.update!(
          status: :cancelled,
          notes: [inbound.notes, "취소 사유: #{reason}"].compact.join("\n"),
          updated_by: user
        )

        { success: true, inbound: inbound }
      end
    rescue ActiveRecord::RecordInvalid => e
      { success: false, errors: [e.message] }
    end

    # 입고 검색
    def search(params = {})
      scope = Inbound.includes(:partner, :inbound_lines)

      scope = scope.where(status: params[:status]) if params[:status].present?

      if params[:from_date].present? && params[:to_date].present?
        scope = scope.where(expected_date: params[:from_date]..params[:to_date])
      elsif params[:from_date].present?
        scope = scope.where('expected_date >= ?', params[:from_date])
      elsif params[:to_date].present?
        scope = scope.where('expected_date <= ?', params[:to_date])
      end

      scope = scope.where(partner_id: params[:partner_id]) if params[:partner_id].present?

      if params[:inbound_number].present?
        scope = scope.where('inbound_number LIKE ?', "%#{params[:inbound_number]}%")
      end

      scope.order(expected_date: :desc, created_at: :desc)
    end

    # 입고 현황 요약
    def summary
      today = Date.current

      {
        today_expected: Inbound.where(expected_date: today).count,
        today_completed: Inbound.where(expected_date: today, status: :completed).count,
        pending_count: Inbound.pending.count,
        this_week_expected: Inbound.where(expected_date: today.beginning_of_week..today.end_of_week).count
      }
    end
  end
end
