module Api
  module V1
    class LocationsController < BaseController
      before_action :set_location, only: [:show, :update, :destroy]

      # GET /api/v1/locations
      def index
        # barcode_or_location_code_eq 파라미터를 Ransack grouping으로 변환
        if params[:q] && params[:q][:barcode_or_location_code_eq]
          search_value = params[:q].delete(:barcode_or_location_code_eq)
          params[:q][:g] = {
            '0' => {
              'm' => 'or',
              'barcode_eq' => search_value,
              'location_code_eq' => search_value
            }
          }
        end

        @q = Location.ransack(params[:q])
        locations = @q.result.order(location_code: :asc)

        result = paginate(locations)

        render_success(
          ActiveModelSerializers::SerializableResource.new(
            result[:data],
            each_serializer: LocationSerializer
          ).as_json,
          meta: result[:meta]
        )
      end

      # GET /api/v1/locations/:id
      def show
        render_success(
          ActiveModelSerializers::SerializableResource.new(
            @location,
            serializer: LocationSerializer
          ).as_json
        )
      end

      # POST /api/v1/locations
      def create
        @location = Location.new(location_params)
        authorize @location

        if @location.save
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @location,
              serializer: LocationSerializer
            ).as_json,
            status: :created
          )
        else
          render_error(@location.errors.full_messages.join(', '))
        end
      end

      # PATCH/PUT /api/v1/locations/:id
      def update
        authorize @location

        # location_code는 수정 불가
        update_params = location_params.except(:location_code)

        if @location.update(update_params)
          render_success(
            ActiveModelSerializers::SerializableResource.new(
              @location,
              serializer: LocationSerializer
            ).as_json
          )
        else
          render_error(@location.errors.full_messages.join(', '))
        end
      end

      # DELETE /api/v1/locations/:id
      def destroy
        authorize @location

        if @location.destroy
          render_success({ message: '로케이션이 삭제되었습니다.' })
        else
          render_error(@location.errors.full_messages.join(', '))
        end
      end

      private

      def set_location
        @location = Location.find(params[:id])
      end

      def location_params
        params.require(:location).permit(
          :location_code,
          :barcode,
          :zone,
          :aisle,
          :rack,
          :level,
          :bin,
          :location_type,
          :active
        )
      end
    end
  end
end
