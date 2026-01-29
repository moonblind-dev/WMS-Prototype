module Api
  module V1
    class CycleCountLineSerializer < ActiveModel::Serializer
      attributes :id, :cycle_count_id, :inventory_id, :expected_quantity,
                 :counted_quantity, :difference, :status, :notes,
                 :created_at, :updated_at

      belongs_to :inventory
    end
  end
end
