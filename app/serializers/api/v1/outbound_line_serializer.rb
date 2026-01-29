module Api
  module V1
    class OutboundLineSerializer < ActiveModel::Serializer
      attributes :id, :line_number, :ordered_quantity, :allocated_quantity,
                 :picked_quantity, :lot_number, :status, :pick_sequence, :notes,
                 :item_id, :location_id, :created_at, :updated_at

      belongs_to :item, serializer: Api::V1::ItemSerializer
      belongs_to :location, serializer: Api::V1::LocationSerializer
    end
  end
end
