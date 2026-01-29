module Api
  module V1
    class InventorySerializer < ActiveModel::Serializer
      attributes :id, :quantity, :allocated_quantity, :available_quantity,
                 :lot_number, :expiry_date, :status, :created_at, :updated_at

      belongs_to :item
      belongs_to :location

      def available_quantity
        object.available_quantity
      end
    end
  end
end
