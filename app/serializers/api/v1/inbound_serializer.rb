module Api
  module V1
    class InboundSerializer < ActiveModel::Serializer
      attributes :id, :inbound_number, :po_number, :container_number,
                 :expected_date, :received_date, :status, :total_lines,
                 :total_quantity, :received_quantity, :notes,
                 :created_at, :updated_at

      belongs_to :partner
      has_many :inbound_lines
    end
  end
end
