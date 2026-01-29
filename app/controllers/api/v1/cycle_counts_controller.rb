module Api
  module V1
    class CycleCountsController < BaseController
      before_action :set_cycle_count, only: [:show, :update, :destroy, :start, :complete, :cancel]

      # GET /api/v1/cycle_counts
      def index
        @q = CycleCount.includes(:location, :counted_by).ransack(params[:q])
        cycle_counts = @q.result.order(created_at: :desc)

        result = paginate(cycle_counts)

        render_success(
          ActiveModelSerializers::SerializableResource.new(
            result[:data],
            each_serializer: CycleCountSerializer,
            include: ['location', 'counted_by']
          ).as_json,
          meta: result[:meta]
        )
      end

      # GET /api/v1/cycle_counts/:id
      def show
        render_success(
          ActiveModelSerializers::SerializableResource.new(
            @cycle_count,
            serializer: CycleCountSerializer,
            include: ['location', 'counted_by', 'cycle_count_lines', 'cycle_count_lines.inventory', 'cycle_count_lines.inventory.item', 'cycle_count_lines.inventory.location']
          ).as_json
        )
      end

      # POST /api/v1/cycle_counts
      def create
        @cycle_count = CycleCount.new(cycle_count_params)
        authorize @cycle_count

        ActiveRecord::Base.transaction do
          if @cycle_count.save
            # 실사 라인 생성
            if params[:inventory_ids].present?
              params[:inventory_ids].each do |inventory_id|
                inventory = Inventory.find(inventory_id)
                @cycle_count.cycle_count_lines.create!(
                  inventory: inventory,
                  expected_quantity: inventory.quantity
                )
              end
            end

            render_success(
              ActiveModelSerializers::SerializableResource.new(
                @cycle_count.reload,
                serializer: CycleCountSerializer,
                include: ['cycle_count_lines']
              ).as_json,
              status: :created
            )
          else
            render_error(@cycle_count.errors.full_messages.join(', '))
          end
        end
      rescue => e
        render_error(e.message)
      end

      # PATCH/PUT /api/v1/cycle_counts/:id
      def update
        authorize @cycle_count

        if @cycle_count.update(cycle_count_params)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @cycle_count,
              serializer: CycleCountSerializer
            ).as_json
          )
        else
          render_error(@cycle_count.errors.full_messages.join(', '))
        end
      end

      # DELETE /api/v1/cycle_counts/:id
      def destroy
        authorize @cycle_count

        if @cycle_count.destroy
          render_success({ message: '실사가 삭제되었습니다.' })
        else
          render_error(@cycle_count.errors.full_messages.join(', '))
        end
      end

      # POST /api/v1/cycle_counts/:id/start
      def start
        authorize @cycle_count

        if @cycle_count.scheduled?
          @cycle_count.update(status: :in_progress)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @cycle_count.reload,
              serializer: CycleCountSerializer
            ).as_json
          )
        else
          render_error('이미 시작된 실사입니다.')
        end
      end

      # POST /api/v1/cycle_counts/:id/complete
      def complete
        authorize @cycle_count

        if @cycle_count.in_progress?
          @cycle_count.update(
            status: :completed,
            completed_at: Time.current,
            counted_by: current_user
          )
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @cycle_count.reload,
              serializer: CycleCountSerializer
            ).as_json
          )
        else
          render_error('진행 중이 아닌 실사입니다.')
        end
      end

      # POST /api/v1/cycle_counts/:id/cancel
      def cancel
        authorize @cycle_count

        if @cycle_count.completed?
          render_error('완료된 실사는 취소할 수 없습니다.')
        else
          @cycle_count.update(status: :cancelled)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @cycle_count.reload,
              serializer: CycleCountSerializer
            ).as_json
          )
        end
      end

      private

      def set_cycle_count
        @cycle_count = CycleCount.find(params[:id])
      end

      def cycle_count_params
        params.require(:cycle_count).permit(
          :count_number,
          :count_date,
          :location_id,
          :notes,
          :status
        )
      end
    end
  end
end
