module Api
  module V1
    class ReturnsController < BaseController
      before_action :set_return, only: [:show, :update, :destroy, :receive, :inspect, :complete, :cancel]

      def index
        @q = Return.includes(:partner, :original_outbound, :received_by, :inspected_by).ransack(params[:q])
        returns = @q.result.order(return_date: :desc, created_at: :desc)

        result = paginate(returns)

        render_success(
          ActiveModelSerializers::SerializableResource.new(
            result[:data],
            each_serializer: ReturnSerializer,
            include: ['partner', 'original_outbound', 'received_by', 'inspected_by']
          ).as_json,
          meta: result[:meta]
        )
      end

      def show
        render_success(
          ActiveModelSerializers::SerializableResource.new(
            @return,
            serializer: ReturnSerializer,
            include: ['partner', 'original_outbound', 'received_by', 'inspected_by', 'return_lines', 'return_lines.item']
          ).as_json
        )
      end

      def create
        @return = Return.new(return_params)

        ActiveRecord::Base.transaction do
          if @return.save
            # Create return lines if provided
            if params[:return_lines].present?
              params[:return_lines].each do |line_params|
                @return.return_lines.create!(
                  item_id: line_params[:item_id],
                  expected_quantity: line_params[:expected_quantity],
                  lot_number: line_params[:lot_number]
                )
              end
            end

            render_success(
              ActiveModelSerializers::SerializableResource.new(
                @return,
                serializer: ReturnSerializer,
                include: ['partner', 'return_lines', 'return_lines.item']
              ).as_json,
              status: :created
            )
          else
            render_error(@return.errors.full_messages, status: :unprocessable_entity)
          end
        end
      rescue ActiveRecord::RecordInvalid => e
        render_error([e.message], status: :unprocessable_entity)
      end

      def update
        if @return.update(return_params)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @return,
              serializer: ReturnSerializer
            ).as_json
          )
        else
          render_error(@return.errors.full_messages, status: :unprocessable_entity)
        end
      end

      def destroy
        if @return.destroy
          head :no_content
        else
          render_error(@return.errors.full_messages, status: :unprocessable_entity)
        end
      end

      def receive
        if @return.receive!(current_user)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @return,
              serializer: ReturnSerializer
            ).as_json
          )
        else
          render_error(['입고 처리를 할 수 없습니다'], status: :unprocessable_entity)
        end
      end

      def inspect
        if @return.inspect_return!(current_user)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @return,
              serializer: ReturnSerializer
            ).as_json
          )
        else
          render_error(['검수 처리를 할 수 없습니다'], status: :unprocessable_entity)
        end
      end

      def complete
        if @return.complete!
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @return,
              serializer: ReturnSerializer
            ).as_json
          )
        else
          render_error(['완료 처리를 할 수 없습니다'], status: :unprocessable_entity)
        end
      end

      def cancel
        if @return.cancel!
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @return,
              serializer: ReturnSerializer
            ).as_json
          )
        else
          render_error(['취소 처리를 할 수 없습니다'], status: :unprocessable_entity)
        end
      end

      private

      def set_return
        @return = Return.includes(:partner, :original_outbound, :received_by, :inspected_by, return_lines: :item).find(params[:id])
      end

      def return_params
        params.require(:return).permit(
          :partner_id,
          :original_outbound_id,
          :return_date,
          :return_reason,
          :notes
        )
      end
    end
  end
end
