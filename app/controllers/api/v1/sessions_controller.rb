module Api
  module V1
    class SessionsController < Devise::SessionsController
      skip_before_action :verify_authenticity_token
      respond_to :json

      def create
        self.resource = warden.authenticate!(auth_options)
        sign_in(resource_name, resource)

        render json: {
          data: {
            id: resource.id,
            email: resource.email,
            name: resource.name,
            role: resource.role
          },
          meta: {
            message: '로그인 성공'
          }
        }, status: :ok
      end

      def destroy
        signed_out = (Devise.sign_out_all_scopes ? sign_out : sign_out(resource_name))

        render json: {
          meta: {
            message: '로그아웃 성공'
          }
        }, status: :ok
      end

      private

      def respond_to_on_destroy
        head :no_content
      end
    end
  end
end
