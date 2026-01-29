module Api
  module V1
    class TransferSerializer < ActiveModel::Serializer
      attributes :id, :transfer_number, :item_id, :from_location_id, :to_location_id,
                 :quantity, :lot_number, :status, :reason, :requested_at, :completed_at,
                 :created_at, :updated_at

      belongs_to :item
      belongs_to :from_location, serializer: LocationSerializer
      belongs_to :to_location, serializer: LocationSerializer
      belongs_to :requested_by, serializer: UserSerializer
      belongs_to :completed_by, serializer: UserSerializer
    end
  end
end
