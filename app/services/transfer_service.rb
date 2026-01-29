class TransferService
  class << self
    # 재고 이동 시작
    def start(transfer)
      return { success: false, error: '이미 시작된 이동입니다.' } unless transfer.status == 'pending'

      # 출발 로케이션 재고 확인
      from_inventory = Inventory.find_by(
        item_id: transfer.item_id,
        location_id: transfer.from_location_id,
        lot_number: transfer.lot_number
      )

      if from_inventory.nil?
        return { success: false, error: '출발 로케이션에 재고가 없습니다.' }
      end

      available_quantity = from_inventory.quantity - from_inventory.allocated_quantity

      if available_quantity < transfer.quantity
        return { success: false, error: '가용 재고가 부족합니다.' }
      end

      ActiveRecord::Base.transaction do
        # 출발 로케이션 재고 예약
        from_inventory.with_lock do
          from_inventory.allocated_quantity += transfer.quantity
          from_inventory.save!
        end

        transfer.status = :in_progress
        transfer.save!
      end

      { success: true, transfer: transfer }
    rescue => e
      { success: false, error: e.message }
    end

    # 재고 이동 완료
    def complete(transfer, user)
      return { success: false, error: '진행 중이 아닌 이동입니다.' } unless transfer.status == 'in_progress'

      ActiveRecord::Base.transaction do
        # 출발 로케이션 재고 차감
        from_inventory = Inventory.find_by(
          item_id: transfer.item_id,
          location_id: transfer.from_location_id,
          lot_number: transfer.lot_number
        )

        from_inventory.with_lock do
          from_inventory.quantity -= transfer.quantity
          from_inventory.allocated_quantity -= transfer.quantity
          from_inventory.save!

          # 재고가 0이 되면 삭제
          from_inventory.destroy if from_inventory.quantity <= 0
        end

        # 도착 로케이션 재고 증가
        to_inventory = Inventory.find_or_initialize_by(
          item_id: transfer.item_id,
          location_id: transfer.to_location_id,
          lot_number: transfer.lot_number
        )

        to_inventory.with_lock do
          to_inventory.quantity ||= 0
          to_inventory.allocated_quantity ||= 0
          to_inventory.quantity += transfer.quantity
          to_inventory.status = :available
          to_inventory.save!
        end

        transfer.status = :completed
        transfer.completed_at = Time.current
        transfer.completed_by = user
        transfer.save!
      end

      { success: true, transfer: transfer }
    rescue => e
      { success: false, error: e.message }
    end

    # 재고 이동 취소
    def cancel(transfer)
      return { success: false, error: '취소할 수 없는 상태입니다.' } if transfer.status == 'completed'

      ActiveRecord::Base.transaction do
        if transfer.status == 'in_progress'
          # 예약된 재고 해제
          from_inventory = Inventory.find_by(
            item_id: transfer.item_id,
            location_id: transfer.from_location_id,
            lot_number: transfer.lot_number
          )

          from_inventory&.with_lock do
            from_inventory.allocated_quantity -= transfer.quantity
            from_inventory.save!
          end
        end

        transfer.status = :cancelled
        transfer.save!
      end

      { success: true, transfer: transfer }
    rescue => e
      { success: false, error: e.message }
    end

    # 재고 이동 실행 (한 번에 완료)
    def execute(transfer, user)
      return { success: false, error: '이미 완료된 이동입니다.' } if transfer.status == 'completed'
      return { success: false, error: '취소된 이동입니다.' } if transfer.status == 'cancelled'

      ActiveRecord::Base.transaction do
        # 출발 로케이션 재고 확인 및 차감
        from_inventory = Inventory.find_by(
          item_id: transfer.item_id,
          location_id: transfer.from_location_id,
          lot_number: transfer.lot_number
        )

        if from_inventory.nil?
          raise StandardError, '출발 로케이션에 재고가 없습니다.'
        end

        available_quantity = from_inventory.quantity - from_inventory.allocated_quantity

        if available_quantity < transfer.quantity
          raise StandardError, '재고가 부족합니다.'
        end

        from_inventory.with_lock do
          from_inventory.quantity -= transfer.quantity
          from_inventory.save!

          # 재고가 0이 되면 삭제
          from_inventory.destroy if from_inventory.quantity <= 0
        end

        # 도착 로케이션 재고 증가
        to_inventory = Inventory.find_or_initialize_by(
          item_id: transfer.item_id,
          location_id: transfer.to_location_id,
          lot_number: transfer.lot_number
        )

        to_inventory.with_lock do
          to_inventory.quantity ||= 0
          to_inventory.allocated_quantity ||= 0
          to_inventory.quantity += transfer.quantity
          to_inventory.status = :available
          to_inventory.save!
        end

        transfer.status = :completed
        transfer.completed_at = Time.current
        transfer.completed_by = user
        transfer.save!
      end

      { success: true, transfer: transfer }
    rescue => e
      { success: false, error: e.message }
    end
  end
end
