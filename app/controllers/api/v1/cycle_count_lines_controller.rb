module Api
  module V1
    class CycleCountLinesController < BaseController
      before_action :set_cycle_count_line, only: [:update, :count]

      # PATCH/PUT /api/v1/cycle_count_lines/:id
      def update
        authorize @cycle_count_line

        if @cycle_count_line.update(cycle_count_line_params)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @cycle_count_line,
              serializer: CycleCountLineSerializer,
              include: ['inventory', 'inventory.item', 'inventory.location']
            ).as_json
          )
        else
          render_error(@cycle_count_line.errors.full_messages.join(', '))
        end
      end

      # POST /api/v1/cycle_count_lines/:id/count
      def count
        authorize @cycle_count_line

        counted_qty = params[:counted_quantity].to_i

        if @cycle_count_line.update(counted_quantity: counted_qty, status: :counted)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @cycle_count_line.reload,
              serializer: CycleCountLineSerializer,
              include: ['inventory', 'inventory.item', 'inventory.location']
            ).as_json
          )
        else
          render_error(@cycle_count_line.errors.full_messages.join(', '))
        end
      end

      private

      def set_cycle_count_line
        @cycle_count_line = CycleCountLine.find(params[:id])
      end

      def cycle_count_line_params
        params.require(:cycle_count_line).permit(
          :counted_quantity,
          :notes,
          :status
        )
      end
    end
  end
end
