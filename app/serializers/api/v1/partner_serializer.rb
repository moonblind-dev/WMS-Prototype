module Api
  module V1
    class PartnerSerializer < ActiveModel::Serializer
      attributes :id, :partner_code, :partner_type, :name, :business_number,
                 :contact_name, :contact_phone, :contact_email, :address,
                 :postal_code, :shipping_method, :notes, :active,
                 :created_at, :updated_at
    end
  end
end
