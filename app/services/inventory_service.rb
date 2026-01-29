class InventoryService
  class << self
    # 재고 검색
    def search(params = {})
      scope = Inventory.includes(:item, :location)

      if params[:item_code].present?
        scope = scope.joins(:item).where('items.item_code LIKE ?', "%#{params[:item_code]}%")
      end

      if params[:item_name].present?
        scope = scope.joins(:item).where('items.name LIKE ?', "%#{params[:item_name]}%")
      end

      if params[:location_code].present?
        scope = scope.joins(:location).where('locations.location_code LIKE ?', "%#{params[:location_code]}%")
      end

      if params[:zone].present?
        scope = scope.joins(:location).where(locations: { zone: params[:zone] })
      end

      if params[:status].present?
        scope = scope.where(status: params[:status])
      end

      scope
    end

    # 품목별 재고 집계
    def by_item(item_id)
      item = Item.find_by(id: item_id)
      return nil unless item

      inventories = Inventory.includes(:location).where(item_id: item_id)

      {
        item: item,
        total_quantity: inventories.sum(:quantity),
        total_allocated: inventories.sum(:allocated_quantity),
        total_available: inventories.sum(:quantity) - inventories.sum(:allocated_quantity),
        locations: inventories.map do |inv|
          {
            location: inv.location,
            quantity: inv.quantity,
            allocated_quantity: inv.allocated_quantity,
            available_quantity: inv.available_quantity,
            lot_number: inv.lot_number,
            status: inv.status
          }
        end
      }
    end

    # 로케이션별 재고 조회
    def by_location(location_id)
      location = Location.find_by(id: location_id)
      return nil unless location

      inventories = Inventory.includes(:item).where(location_id: location_id)

      {
        location: location,
        inventories: inventories,
        total_quantity: inventories.sum(:quantity),
        total_allocated: inventories.sum(:allocated_quantity),
        total_available: inventories.sum(:quantity) - inventories.sum(:allocated_quantity)
      }
    end

    # 안전재고 미달 품목
    def low_stock
      # 품목별 총 재고 집계
      item_stocks = Inventory.group(:item_id)
                             .select('item_id, SUM(quantity) as total_quantity')
                             .index_by(&:item_id)

      Item.where(active: true).where('safety_stock > 0').filter_map do |item|
        current_qty = item_stocks[item.id]&.total_quantity || 0

        if current_qty < item.safety_stock
          {
            item: item,
            current_quantity: current_qty,
            safety_stock: item.safety_stock,
            shortage: item.safety_stock - current_qty
          }
        end
      end
    end

    # 재고 요약
    def summary
      inventories = Inventory.all
      item_stocks = Inventory.group(:item_id)
                             .select('item_id, SUM(quantity) as total_quantity')
                             .index_by(&:item_id)

      low_stock_count = Item.where(active: true).where('safety_stock > 0').count do |item|
        current_qty = item_stocks[item.id]&.total_quantity || 0
        current_qty < item.safety_stock
      end

      {
        total_items: inventories.select(:item_id).distinct.count,
        total_quantity: inventories.sum(:quantity),
        total_allocated: inventories.sum(:allocated_quantity),
        total_available: inventories.sum(:quantity) - inventories.sum(:allocated_quantity),
        low_stock_count: low_stock_count
      }
    end
  end
end
