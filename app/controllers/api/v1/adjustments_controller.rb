module Api
  module V1
    class AdjustmentsController < BaseController
      before_action :set_adjustment, only: [:show, :update, :destroy, :approve, :reject]

      # GET /api/v1/adjustments
      def index
        @q = Adjustment.includes(:item, :location, :requested_by).ransack(params[:q])
        adjustments = @q.result.order(created_at: :desc)

        result = paginate(adjustments)

        render_success(
          ActiveModelSerializers::SerializableResource.new(
            result[:data],
            each_serializer: AdjustmentSerializer
          ).as_json,
          meta: result[:meta]
        )
      end

      # GET /api/v1/adjustments/pending_approval
      def pending_approval
        adjustments = Adjustment.includes(:item, :location, :requested_by)
                                .where(status: :pending, requires_approval: true)
                                .order(created_at: :asc)

        result = paginate(adjustments)

        render_success(
          ActiveModelSerializers::SerializableResource.new(
            result[:data],
            each_serializer: AdjustmentSerializer
          ).as_json,
          meta: result[:meta]
        )
      end

      # GET /api/v1/adjustments/:id
      def show
        render_success(
          ActiveModelSerializers::SerializableResource.new(
            @adjustment,
            serializer: AdjustmentSerializer,
            include: ['item', 'location', 'requested_by', 'approved_by']
          ).as_json
        )
      end

      # POST /api/v1/adjustments
      def create
        @adjustment = Adjustment.new(adjustment_params)
        @adjustment.requested_by = current_user
        authorize @adjustment

        result = AdjustmentService.create(@adjustment)

        if result[:success]
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              result[:adjustment],
              serializer: AdjustmentSerializer
            ).as_json,
            status: :created
          )
        else
          render_error(result[:error])
        end
      end

      # PATCH/PUT /api/v1/adjustments/:id
      def update
        authorize @adjustment

        if @adjustment.update(adjustment_params)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @adjustment,
              serializer: AdjustmentSerializer
            ).as_json
          )
        else
          render_error(@adjustment.errors.full_messages.join(', '))
        end
      end

      # DELETE /api/v1/adjustments/:id
      def destroy
        authorize @adjustment

        if @adjustment.destroy
          render_success({ message: '재고 조정이 삭제되었습니다.' })
        else
          render_error(@adjustment.errors.full_messages.join(', '))
        end
      end

      # POST /api/v1/adjustments/:id/approve
      def approve
        authorize @adjustment

        result = AdjustmentService.approve(@adjustment, current_user)

        if result[:success]
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @adjustment.reload,
              serializer: AdjustmentSerializer
            ).as_json
          )
        else
          render_error(result[:error])
        end
      end

      # POST /api/v1/adjustments/:id/reject
      def reject
        authorize @adjustment

        result = AdjustmentService.reject(@adjustment, current_user, params[:reason])

        if result[:success]
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @adjustment.reload,
              serializer: AdjustmentSerializer
            ).as_json
          )
        else
          render_error(result[:error])
        end
      end

      private

      def set_adjustment
        @adjustment = Adjustment.find(params[:id])
      end

      def adjustment_params
        params.require(:adjustment).permit(
          :adjustment_number,
          :item_id,
          :location_id,
          :lot_number,
          :adjustment_quantity,
          :before_quantity,
          :after_quantity,
          :reason_code,
          :reason_detail,
          :unit_price,
          :total_value
        )
      end
    end
  end
end
