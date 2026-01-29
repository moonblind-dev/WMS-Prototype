module Api
  module V1
    class TransfersController < BaseController
      before_action :set_transfer, only: [:show, :update, :destroy, :start, :complete, :cancel, :execute]

      # GET /api/v1/transfers
      def index
        @q = Transfer.includes(:item, :from_location, :to_location).ransack(params[:q])
        transfers = @q.result.order(created_at: :desc)

        result = paginate(transfers)

        render_success(
          ActiveModelSerializers::SerializableResource.new(
            result[:data],
            each_serializer: TransferSerializer
          ).as_json,
          meta: result[:meta]
        )
      end

      # GET /api/v1/transfers/:id
      def show
        render_success(
          ActiveModelSerializers::SerializableResource.new(
            @transfer,
            serializer: TransferSerializer,
            include: ['item', 'from_location', 'to_location', 'requested_by']
          ).as_json
        )
      end

      # POST /api/v1/transfers
      def create
        @transfer = Transfer.new(transfer_params)
        @transfer.requested_by = current_user
        authorize @transfer

        if @transfer.save
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @transfer,
              serializer: TransferSerializer
            ).as_json,
            status: :created
          )
        else
          render_error(@transfer.errors.full_messages.join(', '))
        end
      end

      # PATCH/PUT /api/v1/transfers/:id
      def update
        authorize @transfer

        if @transfer.update(transfer_params)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @transfer,
              serializer: TransferSerializer
            ).as_json
          )
        else
          render_error(@transfer.errors.full_messages.join(', '))
        end
      end

      # DELETE /api/v1/transfers/:id
      def destroy
        authorize @transfer

        result = TransferService.cancel(@transfer)

        if result[:success]
          render_success({ message: '재고 이동이 취소되었습니다.' })
        else
          render_error(result[:error])
        end
      end

      # POST /api/v1/transfers/:id/start
      def start
        authorize @transfer

        result = TransferService.start(@transfer)

        if result[:success]
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @transfer.reload,
              serializer: TransferSerializer
            ).as_json
          )
        else
          render_error(result[:error])
        end
      end

      # POST /api/v1/transfers/:id/complete
      def complete
        authorize @transfer

        result = TransferService.complete(@transfer, current_user)

        if result[:success]
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @transfer.reload,
              serializer: TransferSerializer
            ).as_json
          )
        else
          render_error(result[:error])
        end
      end

      # POST /api/v1/transfers/:id/cancel
      def cancel
        authorize @transfer

        result = TransferService.cancel(@transfer)

        if result[:success]
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @transfer.reload,
              serializer: TransferSerializer
            ).as_json
          )
        else
          render_error(result[:error])
        end
      end

      # POST /api/v1/transfers/:id/execute
      def execute
        authorize @transfer

        result = TransferService.execute(@transfer, current_user)

        if result[:success]
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @transfer.reload,
              serializer: TransferSerializer
            ).as_json
          )
        else
          render_error(result[:error])
        end
      end

      private

      def set_transfer
        @transfer = Transfer.find(params[:id])
      end

      def transfer_params
        params.require(:transfer).permit(
          :transfer_number,
          :item_id,
          :from_location_id,
          :to_location_id,
          :quantity,
          :lot_number,
          :reason,
          :status
        )
      end
    end
  end
end
