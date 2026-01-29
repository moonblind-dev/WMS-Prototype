class LocationRecommender
  class << self
    # 입고 시 최적 로케이션 추천
    def recommend_for_putaway(item, quantity)
      # 추천 로직 우선순위:
      # 1. 동일 품목이 이미 적재된 로케이션 (재고 통합)
      # 2. 비어있는 로케이션 중 Fast-mover 구역
      # 3. 비어있는 로케이션 중 일반 구역
      # 4. 빈 공간이 있는 로케이션

      # 1. 동일 품목이 있는 로케이션 찾기
      existing_locations = Inventory.where(item_id: item.id, status: :available)
                                   .joins(:location)
                                   .where(locations: { active: true })
                                   .select('locations.*, inventories.quantity as current_quantity')
                                   .order('inventories.quantity ASC')

      if existing_locations.any?
        return {
          location: existing_locations.first.location,
          reason: '동일 품목 적재 위치 (재고 통합)',
          priority: 1
        }
      end

      # 2. 빈 로케이션 찾기 (Fast-mover 우선)
      empty_location = Location.where(active: true, location_type: :fast_mover)
                              .where.not(id: Inventory.select(:location_id))
                              .order(:zone, :aisle, :rack, :level, :bin)
                              .first

      if empty_location
        return {
          location: empty_location,
          reason: '빈 Fast-mover 구역',
          priority: 2
        }
      end

      # 3. 빈 일반 구역 로케이션
      empty_general_location = Location.where(active: true, location_type: :general)
                                      .where.not(id: Inventory.select(:location_id))
                                      .order(:zone, :aisle, :rack, :level, :bin)
                                      .first

      if empty_general_location
        return {
          location: empty_general_location,
          reason: '빈 일반 보관 구역',
          priority: 3
        }
      end

      # 4. 벌크 구역 (대량 입고용)
      if quantity > 100
        bulk_location = Location.where(active: true, location_type: :bulk)
                               .order(:zone, :aisle, :rack)
                               .first

        if bulk_location
          return {
            location: bulk_location,
            reason: '대량 입고 - 벌크 구역',
            priority: 4
          }
        end
      end

      # 추천할 로케이션이 없는 경우
      {
        location: nil,
        reason: '사용 가능한 로케이션이 없습니다.',
        priority: 999
      }
    end

    # 출고 피킹을 위한 로케이션 순서 최적화
    def optimize_picking_sequence(outbound_lines)
      # Zone -> Aisle -> Rack -> Level -> Bin 순서로 정렬
      outbound_lines.joins(item: :inventories)
                   .joins('INNER JOIN locations ON locations.id = inventories.location_id')
                   .where('inventories.quantity - inventories.allocated_quantity > 0')
                   .order('locations.zone, locations.aisle, locations.rack, locations.level, locations.bin')
                   .select('outbound_lines.*, locations.*, inventories.quantity as available_quantity')
    end
  end
end
