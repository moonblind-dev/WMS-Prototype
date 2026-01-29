class DashboardService
  class << self
    # 대시보드 종합 요약
    def summary
      today = Date.today

      {
        today: today.to_s,
        inbound: {
          today_count: Inbound.where('DATE(created_at) = ?', today).count,
          pending_count: Inbound.where(status: :pending).count,
          in_progress_count: Inbound.where(status: :in_progress).count
        },
        outbound: {
          today_count: Outbound.where('DATE(created_at) = ?', today).count,
          pending_count: Outbound.where(status: :pending).count,
          allocated_count: Outbound.where(status: :allocated).count,
          picked_count: Outbound.where(status: :picked).count
        },
        inventory: {
          total_items: Item.active.count,
          total_locations: Location.active.count,
          low_stock_items: low_stock_items_count,
          total_quantity: Inventory.sum(:quantity)
        },
        adjustments: {
          pending_approval: Adjustment.where(status: :pending, requires_approval: true).count
        }
      }
    end

    # 입고 요약 (기간별)
    def inbound_summary(start_date, end_date)
      inbounds = Inbound.where(created_at: start_date..end_date)

      {
        period: {
          start_date: start_date,
          end_date: end_date
        },
        total_count: inbounds.count,
        by_status: inbounds.group(:status).count,
        total_quantity: inbounds.joins(:inbound_lines).sum('inbound_lines.received_quantity'),
        by_partner: inbounds.joins(:partner)
                           .group('partners.name')
                           .count
                           .sort_by { |_, count| -count }
                           .first(10)
                           .to_h,
        daily_trend: inbounds.group("DATE(created_at)").count
      }
    end

    # 출고 요약 (기간별)
    def outbound_summary(start_date, end_date)
      outbounds = Outbound.where(created_at: start_date..end_date)

      {
        period: {
          start_date: start_date,
          end_date: end_date
        },
        total_count: outbounds.count,
        by_status: outbounds.group(:status).count,
        total_quantity: outbounds.joins(:outbound_lines).sum('outbound_lines.picked_quantity'),
        by_partner: outbounds.joins(:partner)
                            .group('partners.name')
                            .count
                            .sort_by { |_, count| -count }
                            .first(10)
                            .to_h,
        daily_trend: outbounds.group("DATE(created_at)").count
      }
    end

    private

    # 안전재고 미달 품목 수
    def low_stock_items_count
      Item.active
          .joins(:inventories)
          .group('items.id')
          .having('SUM(inventories.quantity) < items.safety_stock')
          .count
          .size
    end
  end
end
