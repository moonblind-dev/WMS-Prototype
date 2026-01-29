module Api
  module V1
    class UserSerializer < ActiveModel::Serializer
      attributes :id, :email, :name, :role, :active, :sign_in_count,
                 :current_sign_in_at, :last_sign_in_at, :created_at, :updated_at
    end
  end
end
