module Api
  module V1
    class AdjustmentSerializer < ActiveModel::Serializer
      attributes :id, :adjustment_number, :before_quantity, :adjustment_quantity,
                 :after_quantity, :lot_number, :reason_code, :reason_detail,
                 :unit_price, :total_value, :status, :requires_approval,
                 :approved_at, :created_at, :updated_at

      belongs_to :item
      belongs_to :location
      belongs_to :requested_by, serializer: UserSerializer
      belongs_to :approved_by, serializer: UserSerializer
    end
  end
end
