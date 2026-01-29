module Api
  module V1
    class OutboundSerializer < ActiveModel::Serializer
      attributes :id, :outbound_number, :partner_id, :order_number, :expected_date,
                 :shipped_date, :status, :priority, :total_lines,
                 :total_quantity, :picked_quantity, :tracking_number,
                 :carrier, :shipping_address, :notes, :created_at, :updated_at

      belongs_to :partner, serializer: Api::V1::PartnerSerializer
      has_many :outbound_lines, serializer: Api::V1::OutboundLineSerializer
    end
  end
end
