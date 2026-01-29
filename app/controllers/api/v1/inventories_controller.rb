module Api
  module V1
    class InventoriesController < BaseController
      before_action :set_inventory, only: [:show, :adjust]

      def index
        @inventories = Inventory.includes(:item, :location).ransack(params[:q]).result
        result = paginate(@inventories)

        render json: {
          data: result[:data].map { |inv| serialize_inventory(inv) },
          meta: result[:meta]
        }
      end

      def show
        render json: { data: serialize_inventory(@inventory) }
      end

      def by_item
        if params[:item_id].blank?
          return render_error('item_id 파라미터가 필요합니다.', status: :bad_request)
        end

        result = InventoryService.by_item(params[:item_id])

        if result.nil?
          return render_error('품목을 찾을 수 없습니다.', status: :not_found)
        end

        render json: {
          data: {
            item: serialize_item(result[:item]),
            total_quantity: result[:total_quantity],
            total_allocated: result[:total_allocated],
            total_available: result[:total_available],
            locations: result[:locations].map do |loc|
              {
                location: serialize_location(loc[:location]),
                quantity: loc[:quantity],
                allocated_quantity: loc[:allocated_quantity],
                available_quantity: loc[:available_quantity],
                lot_number: loc[:lot_number],
                status: loc[:status]
              }
            end
          }
        }
      end

      def by_location
        if params[:location_id].blank?
          return render_error('location_id 파라미터가 필요합니다.', status: :bad_request)
        end

        result = InventoryService.by_location(params[:location_id])

        if result.nil?
          return render_error('로케이션을 찾을 수 없습니다.', status: :not_found)
        end

        render json: {
          data: {
            location: serialize_location(result[:location]),
            total_quantity: result[:total_quantity],
            total_allocated: result[:total_allocated],
            total_available: result[:total_available],
            inventories: result[:inventories].map { |inv| serialize_inventory(inv) }
          }
        }
      end

      def low_stock
        result = InventoryService.low_stock

        render json: {
          data: result.map do |item_data|
            {
              item: serialize_item(item_data[:item]),
              current_quantity: item_data[:current_quantity],
              safety_stock: item_data[:safety_stock],
              shortage: item_data[:shortage]
            }
          end
        }
      end

      def summary
        result = InventoryService.summary
        render json: { data: result }
      end

      # 재고 조정
      def adjust
        adjusted_quantity = params[:adjusted_quantity].to_i
        reason = params[:reason]

        if adjusted_quantity.nil?
          return render_error('adjusted_quantity 파라미터가 필요합니다.', status: :bad_request)
        end

        if reason.blank?
          return render_error('reason 파라미터가 필요합니다.', status: :bad_request)
        end

        begin
          old_quantity = @inventory.quantity
          difference = adjusted_quantity - old_quantity

          # 재고 수량 업데이트 (PaperTrail이 자동으로 변경 이력을 기록)
          @inventory.update!(quantity: adjusted_quantity)

          render json: {
            data: serialize_inventory(@inventory.reload),
            message: "재고가 조정되었습니다. (변경: #{difference > 0 ? '+' : ''}#{difference})"
          }
        rescue ActiveRecord::RecordInvalid => e
          render_error(e.message, status: :unprocessable_entity)
        end
      end

      private

      def set_inventory
        @inventory = Inventory.find(params[:id])
      end

      def serialize_inventory(inventory)
        {
          id: inventory.id,
          item_id: inventory.item_id,
          location_id: inventory.location_id,
          quantity: inventory.quantity,
          allocated_quantity: inventory.allocated_quantity,
          available_quantity: inventory.available_quantity,
          lot_number: inventory.lot_number,
          expiry_date: inventory.expiry_date,
          status: inventory.status,
          item: inventory.item ? serialize_item(inventory.item) : nil,
          location: inventory.location ? serialize_location(inventory.location) : nil,
          created_at: inventory.created_at,
          updated_at: inventory.updated_at
        }
      end

      def serialize_item(item)
        {
          id: item.id,
          item_code: item.item_code,
          barcode: item.barcode,
          name: item.name,
          unit: item.unit,
          category: item.category,
          brand: item.brand,
          safety_stock: item.safety_stock
        }
      end

      def serialize_location(location)
        {
          id: location.id,
          location_code: location.location_code,
          barcode: location.barcode,
          zone: location.zone,
          aisle: location.aisle,
          rack: location.rack,
          level: location.level,
          bin: location.bin,
          location_type: location.location_type
        }
      end
    end
  end
end
