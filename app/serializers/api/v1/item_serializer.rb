module Api
  module V1
    class ItemSerializer < ActiveModel::Serializer
      attributes :id, :item_code, :barcode, :name, :specification, :unit,
                 :brand, :category, :width, :height, :depth, :weight,
                 :unit_price, :safety_stock, :location_type, :active,
                 :created_at, :updated_at
    end
  end
end
