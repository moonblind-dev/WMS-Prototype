module Api
  module V1
    class BaseController < ApplicationController
      include Pundit::Authorization

      skip_before_action :verify_authenticity_token
      before_action :authenticate_user!

      rescue_from ActiveRecord::RecordNotFound, with: :not_found
      rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
      rescue_from Pundit::NotAuthorizedError, with: :forbidden

      protected

      # 페이지네이션 헬퍼
      def paginate(scope)
        page = params[:page] || 1
        per_page = [params[:per_page].to_i, 100].min
        per_page = 20 if per_page <= 0

        paginated = scope.page(page).per(per_page)

        {
          data: paginated,
          meta: {
            current_page: paginated.current_page,
            total_pages: paginated.total_pages,
            total_count: paginated.total_count,
            per_page: per_page
          }
        }
      end

      # JSON 응답 헬퍼
      def render_success(data, status: :ok, meta: nil)
        response = { data: data }
        response[:meta] = meta if meta.present?
        render json: response, status: status
      end

      def render_error(message, status: :unprocessable_entity, errors: nil)
        response = { error: message }
        response[:errors] = errors if errors.present?
        render json: response, status: status
      end

      private

      def not_found(exception)
        render_error(exception.message, status: :not_found)
      end

      def unprocessable_entity(exception)
        render_error(
          exception.message,
          status: :unprocessable_entity,
          errors: exception.record&.errors&.full_messages
        )
      end

      def forbidden(exception)
        render_error('권한이 없습니다.', status: :forbidden)
      end
    end
  end
end
