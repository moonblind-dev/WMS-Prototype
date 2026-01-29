module Api
  module V1
    class CycleCountSerializer < ActiveModel::Serializer
      attributes :id, :count_number, :count_date, :location_id, :status,
                 :notes, :completed_at, :created_at, :updated_at

      belongs_to :location, serializer: LocationSerializer
      belongs_to :counted_by, serializer: UserSerializer
      has_many :cycle_count_lines, serializer: CycleCountLineSerializer
    end
  end
end
