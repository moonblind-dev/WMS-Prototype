module Api
  module V1
    class PartnersController < BaseController
      before_action :set_partner, only: [:show, :update, :destroy]

      # GET /api/v1/partners
      def index
        @q = Partner.ransack(params[:q])
        partners = @q.result.order(created_at: :desc)

        result = paginate(partners)

        render_success(
          ActiveModelSerializers::SerializableResource.new(
            result[:data],
            each_serializer: PartnerSerializer
          ).as_json,
          meta: result[:meta]
        )
      end

      # GET /api/v1/partners/:id
      def show
        render_success(
          ActiveModelSerializers::SerializableResource.new(
            @partner,
            serializer: PartnerSerializer
          ).as_json
        )
      end

      # POST /api/v1/partners
      def create
        @partner = Partner.new(partner_params)
        authorize @partner

        if @partner.save
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @partner,
              serializer: PartnerSerializer
            ).as_json,
            status: :created
          )
        else
          render_error(@partner.errors.full_messages.join(', '))
        end
      end

      # PATCH/PUT /api/v1/partners/:id
      def update
        authorize @partner

        # partner_code는 수정 불가
        update_params = partner_params.except(:partner_code)

        if @partner.update(update_params)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @partner,
              serializer: PartnerSerializer
            ).as_json
          )
        else
          render_error(@partner.errors.full_messages.join(', '))
        end
      end

      # DELETE /api/v1/partners/:id
      def destroy
        authorize @partner

        if @partner.destroy
          render_success({ message: '거래처가 삭제되었습니다.' })
        else
          render_error(@partner.errors.full_messages.join(', '))
        end
      end

      private

      def set_partner
        @partner = Partner.find(params[:id])
      end

      def partner_params
        params.require(:partner).permit(
          :partner_code,
          :name,
          :partner_type,
          :contact_name,
          :contact_phone,
          :contact_email,
          :address,
          :active
        )
      end
    end
  end
end
