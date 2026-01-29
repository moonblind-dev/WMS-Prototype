module Api
  module V1
    class OutboundsController < BaseController
      before_action :set_outbound, only: [:update, :destroy, :allocate, :pick, :pack, :ship]
      before_action :set_outbound_with_associations, only: [:show]

      # GET /api/v1/outbounds
      def index
        @q = Outbound.includes(:partner, :outbound_lines).ransack(params[:q])
        outbounds = @q.result.order(created_at: :desc)

        result = paginate(outbounds)

        render_success(
          ActiveModelSerializers::SerializableResource.new(
            result[:data],
            each_serializer: OutboundSerializer
          ).as_json,
          meta: result[:meta]
        )
      end

      # GET /api/v1/outbounds/:id
      def show
        render_success(
          ActiveModelSerializers::SerializableResource.new(
            @outbound,
            serializer: OutboundSerializer,
            include: ['outbound_lines', 'outbound_lines.item', 'outbound_lines.location', 'partner']
          ).as_json
        )
      end

      # POST /api/v1/outbounds
      def create
        @outbound = Outbound.new(outbound_params)
        authorize @outbound

        if @outbound.save
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @outbound,
              serializer: OutboundSerializer
            ).as_json,
            status: :created
          )
        else
          render_error(@outbound.errors.full_messages.join(', '))
        end
      end

      # PATCH/PUT /api/v1/outbounds/:id
      def update
        authorize @outbound

        if @outbound.update(outbound_params)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @outbound,
              serializer: OutboundSerializer
            ).as_json
          )
        else
          render_error(@outbound.errors.full_messages.join(', '))
        end
      end

      # DELETE /api/v1/outbounds/:id
      def destroy
        authorize @outbound

        if @outbound.destroy
          render_success({ message: '출고가 삭제되었습니다.' })
        else
          render_error(@outbound.errors.full_messages.join(', '))
        end
      end

      # POST /api/v1/outbounds/:id/allocate
      def allocate
        authorize @outbound

        result = OutboundService.allocate(@outbound)

        if result[:success]
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @outbound.reload,
              serializer: OutboundSerializer
            ).as_json
          )
        else
          render_error(result[:error])
        end
      end

      # POST /api/v1/outbounds/:id/pick
      def pick
        authorize @outbound

        result = OutboundService.pick(@outbound, pick_params)

        if result[:success]
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @outbound.reload,
              serializer: OutboundSerializer
            ).as_json
          )
        else
          render_error(result[:error])
        end
      end

      # POST /api/v1/outbounds/:id/pack
      def pack
        authorize @outbound

        result = OutboundService.pack(@outbound, pack_params)

        if result[:success]
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @outbound.reload,
              serializer: OutboundSerializer
            ).as_json
          )
        else
          render_error(result[:error])
        end
      end

      # POST /api/v1/outbounds/:id/ship
      def ship
        authorize @outbound

        result = OutboundService.ship(@outbound, ship_params)

        if result[:success]
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @outbound.reload,
              serializer: OutboundSerializer
            ).as_json
          )
        else
          render_error(result[:error])
        end
      end

      private

      def set_outbound
        @outbound = Outbound.find(params[:id])
      end

      def set_outbound_with_associations
        @outbound = Outbound.includes(outbound_lines: [:item, :location], partner: []).find(params[:id])
      end

      def outbound_params
        params.require(:outbound).permit(
          :outbound_number,
          :partner_id,
          :expected_date,
          :priority,
          :status,
          :carrier,
          :shipping_address,
          :notes,
          outbound_lines_attributes: [
            :id,
            :line_number,
            :item_id,
            :ordered_quantity,
            :picked_quantity,
            :location_id,
            :pick_sequence,
            :_destroy
          ]
        )
      end

      def pick_params
        params.permit(:line_id, :location_id, :item_id, :quantity)
      end

      def pack_params
        params.permit(:box_count, :total_weight, :tracking_number, :carrier, :packing_notes)
      end

      def ship_params
        params.permit(:carrier, :tracking_number)
      end
    end
  end
end
