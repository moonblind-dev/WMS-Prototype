module Api
  module V1
    class ItemsController < BaseController
      before_action :set_item, only: [:show, :update, :destroy]

      # GET /api/v1/items
      def index
        # barcode_or_item_code_eq 파라미터를 Ransack grouping으로 변환
        if params[:q] && params[:q][:barcode_or_item_code_eq]
          search_value = params[:q].delete(:barcode_or_item_code_eq)
          params[:q][:g] = {
            '0' => {
              'm' => 'or',
              'barcode_eq' => search_value,
              'item_code_eq' => search_value
            }
          }
        end

        @q = Item.ransack(params[:q])
        items = @q.result.order(created_at: :desc)

        result = paginate(items)

        render_success(
          ActiveModelSerializers::SerializableResource.new(
            result[:data],
            each_serializer: ItemSerializer
          ).as_json,
          meta: result[:meta]
        )
      end

      # GET /api/v1/items/:id
      def show
        render_success(
          ActiveModelSerializers::SerializableResource.new(
            @item,
            serializer: ItemSerializer
          ).as_json
        )
      end

      # POST /api/v1/items
      def create
        @item = Item.new(item_params)
        authorize @item

        if @item.save
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @item,
              serializer: ItemSerializer
            ).as_json,
            status: :created
          )
        else
          render_error(@item.errors.full_messages.join(', '))
        end
      end

      # PATCH/PUT /api/v1/items/:id
      def update
        authorize @item

        # item_code는 수정 불가
        update_params = item_params.except(:item_code)

        if @item.update(update_params)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @item,
              serializer: ItemSerializer
            ).as_json
          )
        else
          render_error(@item.errors.full_messages.join(', '))
        end
      end

      # DELETE /api/v1/items/:id
      def destroy
        authorize @item

        if @item.destroy
          render_success({ message: '품목이 삭제되었습니다.' })
        else
          render_error(@item.errors.full_messages.join(', '))
        end
      end

      private

      def set_item
        @item = Item.find(params[:id])
      end

      def item_params
        params.require(:item).permit(
          :item_code,
          :barcode,
          :name,
          :description,
          :unit,
          :category,
          :brand,
          :width,
          :height,
          :depth,
          :weight,
          :safety_stock,
          :active
        )
      end
    end
  end
end
