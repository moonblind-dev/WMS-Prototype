module Api
  module V1
    class DashboardController < BaseController
      # GET /api/v1/dashboard
      def index
        data = DashboardService.summary

        render_success(data)
      end

      # GET /api/v1/dashboard/inbound_summary
      def inbound_summary
        start_date = params[:start_date] || Date.today.beginning_of_month
        end_date = params[:end_date] || Date.today.end_of_month

        data = DashboardService.inbound_summary(start_date, end_date)

        render_success(data)
      end

      # GET /api/v1/dashboard/outbound_summary
      def outbound_summary
        start_date = params[:start_date] || Date.today.beginning_of_month
        end_date = params[:end_date] || Date.today.end_of_month

        data = DashboardService.outbound_summary(start_date, end_date)

        render_success(data)
      end
    end
  end
end
