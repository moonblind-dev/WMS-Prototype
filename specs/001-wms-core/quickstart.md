# Quick Start Guide: WMS 핵심 기능

**Branch**: `001-wms-core` | **Date**: 2026-01-24

## Prerequisites

### 시스템 요구사항

- Ruby 3.2+
- Node.js 18+ (LTS)
- PostgreSQL 14+ (배포용) / SQLite 3 (개발용)
- Git

### 버전 확인

```bash
ruby -v      # 3.2.0 이상
node -v      # 18.0.0 이상
npm -v       # 9.0.0 이상
psql --version  # 14.0 이상 (선택)
```

---

## Project Setup

### 1. Rails 프로젝트 생성

```bash
# 새 Rails 프로젝트 생성 (SQLite 기본)
rails new wms --skip-hotwire --skip-jbuilder

# 또는 PostgreSQL 사용 시
rails new wms --database=postgresql --skip-hotwire --skip-jbuilder

cd wms
```

### 2. 필수 Gem 추가

`Gemfile`에 다음 gem 추가:

```ruby
# API & Serialization
gem 'active_model_serializers', '~> 0.10'
gem 'ransack', '~> 4.0'
gem 'kaminari', '~> 1.2'

# Authentication & Authorization
gem 'devise', '~> 4.9'
gem 'pundit', '~> 2.3'

# Audit Trail
gem 'paper_trail', '~> 15.0'

# Frontend Integration
gem 'vite_rails', '~> 3.0'

# Development & Testing
group :development, :test do
  gem 'rspec-rails', '~> 6.0'
  gem 'factory_bot_rails', '~> 6.2'
  gem 'faker', '~> 3.0'
end

group :development do
  gem 'rubocop', '~> 1.50', require: false
  gem 'rubocop-rails', '~> 2.19', require: false
end
```

```bash
bundle install
```

### 3. Vite 설치 및 설정

```bash
# Vite Rails 설치
bundle exec vite install

# Vue 3 및 관련 패키지 설치
npm install vue@3 @vitejs/plugin-vue
npm install primevue @primevue/themes primeicons
npm install pinia vue-router@4
npm install axios

# Tailwind CSS 설치
npm install -D tailwindcss postcss autoprefixer
npx tailwindcss init -p

# 개발 도구
npm install -D vitest @vue/test-utils happy-dom
npm install -D eslint eslint-plugin-vue prettier
```

### 4. Vite 설정

`vite.config.ts`:

```typescript
import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import RubyPlugin from 'vite-plugin-ruby'
import { fileURLToPath, URL } from 'node:url'

export default defineConfig({
  plugins: [
    RubyPlugin(),
    vue(),
  ],
  resolve: {
    alias: {
      '@': fileURLToPath(new URL('./app/javascript', import.meta.url))
    }
  }
})
```

### 5. Tailwind 설정

`tailwind.config.js`:

```javascript
/** @type {import('tailwindcss').Config} */
export default {
  content: [
    './app/views/**/*.html.erb',
    './app/javascript/**/*.{js,ts,vue}',
  ],
  theme: {
    extend: {},
  },
  plugins: [],
}
```

`app/javascript/entrypoints/application.css`:

```css
@tailwind base;
@tailwind components;
@tailwind utilities;
```

---

## Authentication Setup

### 1. Devise 설치

```bash
rails generate devise:install
rails generate devise User
```

### 2. User 모델 수정

`app/models/user.rb`:

```ruby
class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :trackable

  enum role: {
    admin: 'admin',
    manager: 'manager',
    receiver: 'receiver',
    picker: 'picker',
    packer: 'packer'
  }

  validates :name, presence: true
  validates :role, presence: true
end
```

### 3. User 마이그레이션 수정

```ruby
# db/migrate/xxx_devise_create_users.rb
class DeviseCreateUsers < ActiveRecord::Migration[7.1]
  def change
    create_table :users do |t|
      ## Database authenticatable
      t.string :email,              null: false, default: ""
      t.string :encrypted_password, null: false, default: ""
      t.string :name,               null: false
      t.string :role,               null: false, default: 'picker'
      t.boolean :active,            null: false, default: true

      ## Recoverable
      t.string   :reset_password_token
      t.datetime :reset_password_sent_at

      ## Rememberable
      t.datetime :remember_created_at

      ## Trackable
      t.integer  :sign_in_count, default: 0, null: false
      t.datetime :current_sign_in_at
      t.datetime :last_sign_in_at
      t.string   :current_sign_in_ip
      t.string   :last_sign_in_ip

      t.timestamps null: false
    end

    add_index :users, :email,                unique: true
    add_index :users, :reset_password_token, unique: true
    add_index :users, :role
  end
end
```

---

## Database Setup

### 1. 마이그레이션 생성

```bash
# 핵심 모델 마이그레이션
rails generate migration CreateItems
rails generate migration CreateLocations
rails generate migration CreatePartners
rails generate migration CreateInventories
rails generate migration CreateInbounds
rails generate migration CreateInboundLines
rails generate migration CreateOutbounds
rails generate migration CreateOutboundLines
rails generate migration CreateTransfers
rails generate migration CreateAdjustments
```

### 2. 마이그레이션 실행

```bash
rails db:migrate
```

### 3. Seed 데이터

`db/seeds.rb`:

```ruby
# 관리자 계정 생성
User.find_or_create_by!(email: 'admin@example.com') do |user|
  user.name = '시스템 관리자'
  user.password = 'password123'
  user.role = :admin
end

# 테스트용 로케이션 생성
%w[A B C].each do |zone|
  (1..3).each do |aisle|
    (1..4).each do |rack|
      (1..4).each do |level|
        code = "#{zone}-#{aisle.to_s.rjust(2, '0')}-#{rack.to_s.rjust(2, '0')}-#{level.to_s.rjust(2, '0')}"
        Location.find_or_create_by!(location_code: code) do |loc|
          loc.barcode = "LOC#{code.gsub('-', '')}"
          loc.zone = zone
          loc.aisle = aisle.to_s
          loc.rack = rack.to_s
          loc.level = level.to_s
          loc.location_type = zone == 'A' ? :fast_mover : :general
        end
      end
    end
  end
end

puts "Seed data created successfully!"
```

```bash
rails db:seed
```

---

## Frontend Structure

### 디렉토리 구조

```
app/javascript/
├── entrypoints/
│   ├── application.js      # 메인 엔트리포인트
│   └── application.css     # Tailwind CSS
├── App.vue                  # 루트 컴포넌트
├── components/
│   ├── layout/
│   │   ├── AppLayout.vue
│   │   ├── AppSidebar.vue
│   │   └── AppTopbar.vue
│   ├── common/
│   │   ├── DataTableLazy.vue
│   │   ├── BarcodeInput.vue
│   │   └── SearchPanel.vue
│   └── [feature]/
├── pages/
│   ├── DashboardPage.vue
│   ├── items/
│   ├── locations/
│   └── ...
├── stores/
│   ├── auth.js
│   └── app.js
├── services/
│   └── api.js
└── router/
    └── index.js
```

### 메인 엔트리포인트

`app/javascript/entrypoints/application.js`:

```javascript
import { createApp } from 'vue'
import { createPinia } from 'pinia'
import PrimeVue from 'primevue/config'
import Aura from '@primevue/themes/aura'
import ToastService from 'primevue/toastservice'
import ConfirmationService from 'primevue/confirmationservice'

import App from '@/App.vue'
import router from '@/router'

import 'primeicons/primeicons.css'
import './application.css'

const app = createApp(App)

app.use(createPinia())
app.use(router)
app.use(PrimeVue, {
  theme: {
    preset: Aura
  }
})
app.use(ToastService)
app.use(ConfirmationService)

app.mount('#app')
```

### API 서비스

`app/javascript/services/api.js`:

```javascript
import axios from 'axios'

const api = axios.create({
  baseURL: '/api/v1',
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'application/json'
  },
  withCredentials: true
})

// CSRF 토큰 설정
const csrfToken = document.querySelector('meta[name="csrf-token"]')?.content
if (csrfToken) {
  api.defaults.headers.common['X-CSRF-Token'] = csrfToken
}

// 응답 인터셉터
api.interceptors.response.use(
  response => response,
  error => {
    if (error.response?.status === 401) {
      window.location.href = '/login'
    }
    return Promise.reject(error)
  }
)

export default api
```

### DataTable Lazy Loading 컴포넌트

`app/javascript/components/common/DataTableLazy.vue`:

```vue
<script setup>
import { ref, watch, onMounted } from 'vue'
import DataTable from 'primevue/datatable'
import Column from 'primevue/column'
import api from '@/services/api'

const props = defineProps({
  endpoint: { type: String, required: true },
  columns: { type: Array, required: true },
  filters: { type: Object, default: () => ({}) }
})

const emit = defineEmits(['row-select'])

const loading = ref(false)
const data = ref([])
const totalRecords = ref(0)
const lazyParams = ref({
  first: 0,
  rows: 20,
  sortField: null,
  sortOrder: null
})

const loadData = async () => {
  loading.value = true
  try {
    const params = {
      page: Math.floor(lazyParams.value.first / lazyParams.value.rows),
      rows: lazyParams.value.rows,
      sortField: lazyParams.value.sortField,
      sortOrder: lazyParams.value.sortOrder,
      ...props.filters
    }

    const response = await api.get(props.endpoint, { params })
    data.value = response.data.data
    totalRecords.value = response.data.totalRecords
  } catch (error) {
    console.error('Failed to load data:', error)
  } finally {
    loading.value = false
  }
}

const onPage = (event) => {
  lazyParams.value = { ...lazyParams.value, ...event }
  loadData()
}

const onSort = (event) => {
  lazyParams.value = { ...lazyParams.value, ...event }
  loadData()
}

watch(() => props.filters, loadData, { deep: true })
onMounted(loadData)

defineExpose({ refresh: loadData })
</script>

<template>
  <DataTable
    :value="data"
    :loading="loading"
    :lazy="true"
    :paginator="true"
    :rows="lazyParams.rows"
    :totalRecords="totalRecords"
    :rowsPerPageOptions="[10, 20, 50]"
    size="small"
    @page="onPage"
    @sort="onSort"
    @row-select="$emit('row-select', $event)"
  >
    <Column
      v-for="col in columns"
      :key="col.field"
      :field="col.field"
      :header="col.header"
      :sortable="col.sortable"
    />
  </DataTable>
</template>
```

---

## Backend Structure

### API 컨트롤러 기본 구조

`app/controllers/api/v1/base_controller.rb`:

```ruby
module Api
  module V1
    class BaseController < ApplicationController
      before_action :authenticate_user!

      rescue_from ActiveRecord::RecordNotFound, with: :not_found
      rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity

      private

      def render_list(records, total)
        render json: {
          data: records,
          totalRecords: total
        }
      end

      def render_item(record)
        render json: { data: record }
      end

      def not_found
        render json: {
          error: { code: 'NOT_FOUND', message: '리소스를 찾을 수 없습니다' }
        }, status: :not_found
      end

      def unprocessable_entity(exception)
        render json: {
          error: {
            code: 'VALIDATION_ERROR',
            message: '유효성 검증 실패',
            details: exception.record.errors.messages
          }
        }, status: :unprocessable_entity
      end

      # PrimeVue DataTable 파라미터 처리
      def page_params
        page = (params[:page].to_i || 0) + 1  # 0-based → 1-based
        per_page = params[:rows].to_i.positive? ? params[:rows].to_i : 20
        { page: page, per_page: per_page }
      end

      def sort_params
        return {} unless params[:sortField].present?

        direction = params[:sortOrder].to_i == -1 ? :desc : :asc
        { "#{params[:sortField]}": direction }
      end
    end
  end
end
```

### 예시 컨트롤러

`app/controllers/api/v1/items_controller.rb`:

```ruby
module Api
  module V1
    class ItemsController < BaseController
      def index
        q = Item.ransack(params[:q])
        q.sorts = sort_params.map { |k, v| "#{k} #{v}" } if sort_params.any?

        items = q.result
                 .page(page_params[:page])
                 .per(page_params[:per_page])

        render_list(
          ActiveModelSerializers::SerializableResource.new(items),
          q.result.count
        )
      end

      def show
        item = Item.find(params[:id])
        render_item(ItemSerializer.new(item))
      end

      def create
        item = Item.create!(item_params)
        render_item(ItemSerializer.new(item)), status: :created
      end

      def update
        item = Item.find(params[:id])
        item.update!(item_params)
        render_item(ItemSerializer.new(item))
      end

      def destroy
        item = Item.find(params[:id])
        item.update!(active: false)
        head :ok
      end

      private

      def item_params
        params.require(:item).permit(
          :item_code, :barcode, :name, :specification, :unit,
          :brand, :category, :width, :height, :depth, :weight,
          :unit_price, :safety_stock
        )
      end
    end
  end
end
```

---

## Testing Setup

### RSpec 설정

```bash
rails generate rspec:install
```

`spec/rails_helper.rb`:

```ruby
require 'spec_helper'
ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'

require 'rspec/rails'
require 'factory_bot_rails'

RSpec.configure do |config|
  config.include FactoryBot::Syntax::Methods
  config.include Devise::Test::IntegrationHelpers, type: :request

  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
end
```

### Factory 예시

`spec/factories/items.rb`:

```ruby
FactoryBot.define do
  factory :item do
    sequence(:item_code) { |n| "ITEM-#{n.to_s.rjust(5, '0')}" }
    sequence(:barcode) { |n| "8801234#{n.to_s.rjust(6, '0')}" }
    name { Faker::Commerce.product_name }
    specification { "#{rand(10..100)}cm x #{rand(10..100)}cm" }
    unit { %w[EA BOX SET].sample }
    brand { Faker::Company.name }
    active { true }
  end
end
```

### Request Spec 예시

`spec/requests/api/v1/items_spec.rb`:

```ruby
require 'rails_helper'

RSpec.describe 'Api::V1::Items', type: :request do
  let(:user) { create(:user, role: :admin) }

  before { sign_in user }

  describe 'GET /api/v1/items' do
    before { create_list(:item, 25) }

    it 'returns paginated items' do
      get '/api/v1/items', params: { page: 0, rows: 10 }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].length).to eq(10)
      expect(json['totalRecords']).to eq(25)
    end
  end
end
```

---

## Routes Configuration

`config/routes.rb`:

```ruby
Rails.application.routes.draw do
  devise_for :users

  namespace :api do
    namespace :v1 do
      # Auth
      resource :session, only: [:create, :destroy] do
        get :me, on: :collection
      end

      # Master Data
      resources :items do
        get 'barcode/:barcode', on: :collection, action: :show_by_barcode
      end
      resources :locations do
        get 'barcode/:barcode', on: :collection, action: :show_by_barcode
        get :recommend, on: :collection
      end
      resources :partners

      # Inventory
      resources :inventories, only: [:index, :show] do
        get 'by-item/:item_id', on: :collection, action: :by_item
        get 'by-location/:location_id', on: :collection, action: :by_location
        get :low_stock, on: :collection
      end

      # Transactions
      resources :inbounds do
        member do
          post :receive
          post :putaway
          post :complete
        end
      end

      resources :outbounds do
        member do
          post :allocate
          get :picking_list
          post :pick
          post :pack
          post :ship
        end
      end

      resources :transfers do
        post :complete, on: :member
      end

      resources :adjustments do
        member do
          post :approve
          post :reject
        end
      end

      # Dashboard
      get 'dashboard', to: 'dashboard#index'
      get 'dashboard/inbound-summary', to: 'dashboard#inbound_summary'
      get 'dashboard/outbound-summary', to: 'dashboard#outbound_summary'
    end
  end

  # SPA 진입점
  root 'home#index'
  get '*path', to: 'home#index', constraints: ->(req) { !req.xhr? && req.format.html? }
end
```

---

## Development Commands

```bash
# 서버 실행
bin/dev

# 또는 개별 실행
rails server
npm run dev

# 테스트 실행
bundle exec rspec

# Lint 실행
bundle exec rubocop
npm run lint

# 마이그레이션
rails db:migrate
rails db:rollback

# 콘솔
rails console
```

---

## Next Steps

1. [ ] 마이그레이션 파일 작성 (data-model.md 참조)
2. [ ] 모델 및 Serializer 구현
3. [ ] API 컨트롤러 구현
4. [ ] 서비스 클래스 구현 (InventoryService, InboundService 등)
5. [ ] Vue 컴포넌트 구현
6. [ ] 테스트 작성
7. [ ] Pundit 정책 구현
