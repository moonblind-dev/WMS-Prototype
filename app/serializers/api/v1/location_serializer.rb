module Api
  module V1
    class LocationSerializer < ActiveModel::Serializer
      attributes :id, :location_code, :barcode, :zone, :aisle, :rack,
                 :level, :bin, :location_type, :max_capacity, :current_weight,
                 :max_weight, :active, :created_at, :updated_at
    end
  end
end
