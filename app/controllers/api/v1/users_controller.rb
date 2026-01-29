module Api
  module V1
    class UsersController < BaseController
      before_action :set_user, only: [:show, :update, :destroy]

      def index
        @users = User.ransack(params[:q]).result
        result = paginate(@users)
        render_success(result[:data], meta: result[:meta])
      end

      def show
        render_success(@user)
      end

      def me
        render_success(current_user)
      end

      def create
        @user = User.new(user_params)
        authorize @user

        if @user.save
          render_success(@user, status: :created)
        else
          render_error('사용자 생성 실패', errors: @user.errors.full_messages)
        end
      end

      def update
        authorize @user

        if @user.update(user_params)
          render_success(@user)
        else
          render_error('사용자 수정 실패', errors: @user.errors.full_messages)
        end
      end

      def destroy
        authorize @user
        @user.destroy
        head :no_content
      end

      private

      def set_user
        @user = User.find(params[:id])
      end

      def user_params
        params.require(:user).permit(:email, :name, :role, :password, :password_confirmation, :active)
      end
    end
  end
end
