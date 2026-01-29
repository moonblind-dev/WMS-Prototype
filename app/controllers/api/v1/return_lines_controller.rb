module Api
  module V1
    class ReturnLinesController < BaseController
      before_action :set_return_line, only: [:update, :receive, :inspect_line]

      def update
        if @return_line.update(return_line_params)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @return_line,
              serializer: ReturnLineSerializer
            ).as_json
          )
        else
          render_error(@return_line.errors.full_messages, status: :unprocessable_entity)
        end
      end

      def receive
        received_quantity = params[:received_quantity].to_i
        condition = params[:condition]

        if @return_line.receive(received_quantity, condition)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @return_line,
              serializer: ReturnLineSerializer
            ).as_json
          )
        else
          render_error(@return_line.errors.full_messages, status: :unprocessable_entity)
        end
      end

      def inspect_line
        disposition = params[:disposition]
        notes = params[:notes]

        if @return_line.inspect_item(disposition, notes)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @return_line,
              serializer: ReturnLineSerializer
            ).as_json
          )
        else
          render_error(@return_line.errors.full_messages, status: :unprocessable_entity)
        end
      end

      private

      def set_return_line
        @return_line = ReturnLine.includes(:return, :item).find(params[:id])
      end

      def return_line_params
        params.require(:return_line).permit(
          :expected_quantity,
          :received_quantity,
          :condition,
          :disposition,
          :lot_number,
          :notes
        )
      end
    end
  end
end
