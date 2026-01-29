class AdjustmentService
  APPROVAL_THRESHOLD = 1_000_000 # 100만원 이상은 승인 필요

  class << self
    # 재고 조정 생성
    def create(adjustment)
      ActiveRecord::Base.transaction do
        # 현재 재고 확인
        inventory = Inventory.find_by(
          item_id: adjustment.item_id,
          location_id: adjustment.location_id,
          lot_number: adjustment.lot_number
        )

        if inventory.nil?
          # 재고가 없는 경우 - 새로 생성 (양수 조정만 허용)
          if adjustment.adjustment_quantity <= 0
            raise ActiveRecord::Rollback, '재고가 없는 로케이션은 양수 조정만 가능합니다.'
          end

          adjustment.before_quantity = 0
          adjustment.after_quantity = adjustment.adjustment_quantity
        else
          adjustment.before_quantity = inventory.quantity
          adjustment.after_quantity = inventory.quantity + adjustment.adjustment_quantity

          if adjustment.after_quantity < 0
            raise ActiveRecord::Rollback, '조정 후 재고가 음수가 될 수 없습니다.'
          end
        end

        # 금액 계산
        if adjustment.unit_price.present?
          adjustment.total_value = adjustment.adjustment_quantity.abs * adjustment.unit_price
        end

        # 승인 필요 여부 판단
        if adjustment.total_value.present? && adjustment.total_value >= APPROVAL_THRESHOLD
          adjustment.requires_approval = true
          adjustment.status = :pending
        else
          adjustment.requires_approval = false
          adjustment.status = :approved
          adjustment.approved_at = Time.current
          adjustment.approved_by = adjustment.requested_by
        end

        adjustment.save!

        # 승인이 필요 없는 경우 즉시 재고 반영
        apply_adjustment(adjustment) unless adjustment.requires_approval

      end

      { success: true, adjustment: adjustment }
    rescue => e
      { success: false, error: e.message }
    end

    # 재고 조정 승인
    def approve(adjustment, user)
      return { success: false, error: '이미 처리된 조정입니다.' } unless adjustment.status == 'pending'

      ActiveRecord::Base.transaction do
        adjustment.status = :approved
        adjustment.approved_at = Time.current
        adjustment.approved_by = user
        adjustment.save!

        apply_adjustment(adjustment)
      end

      { success: true, adjustment: adjustment }
    rescue => e
      { success: false, error: e.message }
    end

    # 재고 조정 반려
    def reject(adjustment, user, reason)
      return { success: false, error: '이미 처리된 조정입니다.' } unless adjustment.status == 'pending'

      adjustment.status = :rejected
      adjustment.approved_at = Time.current
      adjustment.approved_by = user
      adjustment.reason_detail = "#{adjustment.reason_detail}\n[반려 사유: #{reason}]"
      adjustment.save!

      { success: true, adjustment: adjustment }
    rescue => e
      { success: false, error: e.message }
    end

    private

    # 재고 조정 실제 반영
    def apply_adjustment(adjustment)
      inventory = Inventory.find_or_initialize_by(
        item_id: adjustment.item_id,
        location_id: adjustment.location_id,
        lot_number: adjustment.lot_number
      )

      inventory.with_lock do
        inventory.quantity ||= 0
        inventory.allocated_quantity ||= 0
        inventory.quantity = adjustment.after_quantity
        inventory.status = :available
        inventory.save!

        # 재고가 0 이하가 되면 삭제
        inventory.destroy if inventory.quantity <= 0
      end
    end
  end
end
