module Api
  module V1
    class InboundsController < BaseController
      before_action :set_inbound, only: [:show, :update, :destroy, :receive, :putaway, :complete]

      def index
        @inbounds = Inbound.includes(:partner, :inbound_lines).ransack(params[:q]).result
        result = paginate(@inbounds.order(expected_date: :desc, created_at: :desc))

        render json: {
          data: result[:data].map { |inbound| serialize_inbound(inbound) },
          meta: result[:meta]
        }
      end

      def show
        render json: { data: serialize_inbound_detail(@inbound) }
      end

      def create
        result = InboundService.create_inbound(inbound_params, current_user)

        if result[:success]
          render json: { data: serialize_inbound_detail(result[:inbound]) }, status: :created
        else
          render_error(result[:errors].join(', '), status: :unprocessable_entity)
        end
      end

      def update
        result = InboundService.update_inbound(@inbound, inbound_params, current_user)

        if result[:success]
          render json: { data: serialize_inbound_detail(result[:inbound]) }
        else
          render_error(result[:errors].join(', '), status: :unprocessable_entity)
        end
      end

      def destroy
        result = InboundService.cancel(@inbound, params[:reason], current_user)

        if result[:success]
          render json: { data: serialize_inbound(result[:inbound]) }
        else
          render_error(result[:errors].join(', '), status: :unprocessable_entity)
        end
      end

      # 입고 검수
      def receive
        result = InboundService.receive(@inbound, receive_params, current_user)

        if result[:success]
          render json: { data: serialize_inbound_detail(result[:inbound]) }
        else
          render_error(result[:errors].join(', '), status: :unprocessable_entity)
        end
      end

      # 적치 처리
      def putaway
        result = InboundService.putaway(@inbound, putaway_params, current_user)

        if result[:success]
          render json: { data: serialize_inbound_detail(result[:inbound]) }
        else
          render_error(result[:errors].join(', '), status: :unprocessable_entity)
        end
      end

      # 입고 완료
      def complete
        result = InboundService.complete(@inbound, current_user)

        if result[:success]
          render json: { data: serialize_inbound(result[:inbound]) }
        else
          render_error(result[:errors].join(', '), status: :unprocessable_entity)
        end
      end

      private

      def set_inbound
        @inbound = Inbound.find(params[:id])
      end

      def inbound_params
        params.permit(
          :partner_id, :expected_date, :po_number, :container_number, :notes,
          lines: [:item_id, :expected_quantity, :lot_number, :expiry_date]
        )
      end

      def receive_params
        params.permit(lines: [:id, :received_quantity, :defect_quantity])
      end

      def putaway_params
        params.permit(lines: [:id, :location_id, :quantity, :lot_number])
      end

      def serialize_inbound(inbound)
        {
          id: inbound.id,
          inbound_number: inbound.inbound_number,
          status: inbound.status,
          expected_date: inbound.expected_date,
          received_date: inbound.received_date,
          total_lines: inbound.inbound_lines.count,
          total_quantity: inbound.inbound_lines.sum(:expected_quantity),
          received_quantity: inbound.inbound_lines.sum(:received_quantity),
          partner: inbound.partner ? serialize_partner(inbound.partner) : nil,
          notes: inbound.notes,
          created_at: inbound.created_at,
          updated_at: inbound.updated_at
        }
      end

      def serialize_inbound_detail(inbound)
        serialize_inbound(inbound).merge(
          po_number: inbound.po_number,
          container_number: inbound.container_number,
          lines: inbound.inbound_lines.includes(:item, :location).map { |line| serialize_line(line) }
        )
      end

      def serialize_line(line)
        {
          id: line.id,
          line_number: line.line_number,
          status: line.status,
          expected_quantity: line.expected_quantity,
          received_quantity: line.received_quantity,
          defect_quantity: line.defect_quantity,
          lot_number: line.lot_number,
          expiry_date: line.expiry_date,
          item_id: line.item_id,
          location_id: line.location_id,
          item: line.item ? serialize_item(line.item) : nil,
          location: line.location ? serialize_location(line.location) : nil
        }
      end

      def serialize_partner(partner)
        {
          id: partner.id,
          partner_code: partner.partner_code,
          name: partner.name,
          partner_type: partner.partner_type
        }
      end

      def serialize_item(item)
        {
          id: item.id,
          item_code: item.item_code,
          name: item.name,
          unit: item.unit
        }
      end

      def serialize_location(location)
        {
          id: location.id,
          location_code: location.location_code,
          zone: location.zone
        }
      end
    end
  end
end
