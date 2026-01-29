# Tasks: WMS 핵심 기능

**Input**: Design documents from `/specs/001-wms-core/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/api-v1.yaml

**Tests**: 테스트는 명시적 요청 시에만 생성 (기본 미포함)

**Organization**: 태스크는 사용자 스토리별로 그룹화되어 독립적 구현 및 테스트 가능

## Format: `[ID] [P?] [Story] Description`

- **[P]**: 병렬 실행 가능 (다른 파일, 의존성 없음)
- **[Story]**: 해당 태스크가 속한 사용자 스토리 (US1, US2, ...)
- 설명에 정확한 파일 경로 포함

## Path Conventions

- **Backend**: `app/` (Rails 표준 구조)
- **Frontend**: `app/javascript/` (Vite Rails 구조)
- **Tests**: `spec/` (RSpec)
- **Database**: `db/migrate/`

---

## Phase 1: Setup (프로젝트 초기화)

**Purpose**: Rails + Vue 프로젝트 기본 구조 설정

- [x] T001 Create Rails 7.1+ project with `rails new wms --skip-hotwire --skip-jbuilder`
- [x] T002 Configure Gemfile with required gems (devise, pundit, ransack, kaminari, paper_trail, active_model_serializers, vite_rails) in Gemfile
- [x] T003 [P] Install Vite Rails with `bundle exec vite install`
- [x] T004 [P] Install Vue 3 and dependencies with `npm install vue@3 @vitejs/plugin-vue primevue @primevue/themes primeicons pinia vue-router@4 axios`
- [x] T005 [P] Install Tailwind CSS with `npm install -D tailwindcss postcss autoprefixer && npx tailwindcss init -p`
- [x] T006 Configure vite.config.ts with Vue plugin and aliases in vite.config.ts
- [x] T007 Configure tailwind.config.js with content paths in tailwind.config.js
- [x] T008 [P] Setup RSpec with `rails generate rspec:install`
- [x] T009 [P] Configure ESLint and Prettier for frontend in .eslintrc.js and .prettierrc

---

## Phase 2: Foundational (기반 인프라)

**Purpose**: 모든 사용자 스토리에 필요한 핵심 인프라

**⚠️ CRITICAL**: 이 단계 완료 전 사용자 스토리 작업 불가

### Database & Models

- [ ] T010 Generate User model with Devise: `rails generate devise:install && rails generate devise User`
- [ ] T011 Create users migration with role, name, active fields in db/migrate/xxx_devise_create_users.rb
- [ ] T012 [P] Create items migration with all fields from data-model.md in db/migrate/xxx_create_items.rb
- [ ] T013 [P] Create locations migration with zone/aisle/rack/level/bin hierarchy in db/migrate/xxx_create_locations.rb
- [ ] T014 [P] Create partners migration with partner_type enum in db/migrate/xxx_create_partners.rb
- [ ] T015 [P] Create inventories migration with composite index and lock_version in db/migrate/xxx_create_inventories.rb
- [ ] T016 [P] Create inbounds and inbound_lines migrations in db/migrate/xxx_create_inbounds.rb
- [ ] T017 [P] Create outbounds and outbound_lines migrations in db/migrate/xxx_create_outbounds.rb
- [ ] T018 [P] Create transfers migration in db/migrate/xxx_create_transfers.rb
- [ ] T019 [P] Create adjustments migration with requires_approval flag in db/migrate/xxx_create_adjustments.rb
- [ ] T020 Run migrations with `rails db:migrate`

### Core Models

- [ ] T021 [P] Implement User model with role enum and Devise modules in app/models/user.rb
- [ ] T022 [P] Implement Item model with validations and scopes in app/models/item.rb
- [ ] T023 [P] Implement Location model with hierarchy methods in app/models/location.rb
- [ ] T024 [P] Implement Partner model with partner_type enum in app/models/partner.rb
- [ ] T025 Implement Inventory model with pessimistic locking and available_quantity in app/models/inventory.rb
- [ ] T026 [P] Implement Inbound and InboundLine models with associations in app/models/inbound.rb and app/models/inbound_line.rb
- [ ] T027 [P] Implement Outbound and OutboundLine models with associations in app/models/outbound.rb and app/models/outbound_line.rb
- [ ] T028 [P] Implement Transfer model with status enum in app/models/transfer.rb
- [ ] T029 [P] Implement Adjustment model with approval logic in app/models/adjustment.rb

### API Infrastructure

- [ ] T030 Create Api::V1::BaseController with pagination helpers in app/controllers/api/v1/base_controller.rb
- [ ] T031 [P] Create Api::V1::SessionsController for authentication in app/controllers/api/v1/sessions_controller.rb
- [ ] T032 [P] Configure routes for API v1 namespace in config/routes.rb
- [ ] T033 [P] Create base serializers for all models in app/serializers/api/v1/
- [ ] T034 Setup Pundit with ApplicationPolicy in app/policies/application_policy.rb
- [ ] T035 Configure PaperTrail for audit trail in config/initializers/paper_trail.rb

### Frontend Infrastructure

- [ ] T036 Create main Vue entry point with PrimeVue and Pinia in app/javascript/entrypoints/application.js
- [ ] T037 [P] Create Tailwind CSS entry point in app/javascript/entrypoints/application.css
- [ ] T038 [P] Create API service with axios interceptors in app/javascript/services/api.js
- [ ] T039 Create Vue Router with route definitions in app/javascript/router/index.js
- [ ] T040 [P] Create auth store with login/logout actions in app/javascript/stores/auth.js
- [ ] T041 [P] Create app store for global UI state in app/javascript/stores/app.js
- [ ] T042 Create AppLayout.vue with sidebar and topbar in app/javascript/components/layout/AppLayout.vue
- [ ] T043 [P] Create AppSidebar.vue with navigation menu in app/javascript/components/layout/AppSidebar.vue
- [ ] T044 [P] Create AppTopbar.vue with user info and logout in app/javascript/components/layout/AppTopbar.vue
- [ ] T045 Create DataTableLazy.vue reusable component in app/javascript/components/common/DataTableLazy.vue
- [ ] T046 [P] Create BarcodeInput.vue component with Enter key handling in app/javascript/components/common/BarcodeInput.vue
- [ ] T047 [P] Create SearchPanel.vue component in app/javascript/components/common/SearchPanel.vue
- [ ] T048 Create HomeController for SPA entry point in app/controllers/home_controller.rb
- [ ] T049 Create app/views/home/index.html.erb with Vite tags

### Seed Data

- [ ] T050 Create db/seeds.rb with admin user and sample locations

**Checkpoint**: 기반 인프라 완료 - 사용자 스토리 구현 시작 가능

---

## Phase 3: User Story 1 - 재고 조회 및 추적 (Priority: P1) 🎯 MVP

**Goal**: 창고 관리자가 품목별/로케이션별 재고 현황을 실시간으로 조회

**Independent Test**: 품목 코드 또는 로케이션으로 검색하여 정확한 재고 수량과 위치 정보 확인

### Backend Implementation

- [ ] T051 [US1] Create InventoryService with query methods in app/services/inventory_service.rb
- [ ] T052 [US1] Implement Api::V1::InventoriesController#index with Ransack in app/controllers/api/v1/inventories_controller.rb
- [ ] T053 [US1] Implement Api::V1::InventoriesController#show in app/controllers/api/v1/inventories_controller.rb
- [ ] T054 [US1] Implement by_item and by_location actions in app/controllers/api/v1/inventories_controller.rb
- [ ] T055 [US1] Implement low_stock action for safety stock alerts in app/controllers/api/v1/inventories_controller.rb
- [ ] T056 [US1] Create InventorySerializer with item and location includes in app/serializers/api/v1/inventory_serializer.rb
- [ ] T057 [US1] Create InventoryPolicy for RBAC in app/policies/inventory_policy.rb

### Frontend Implementation

- [ ] T058 [US1] Create InventoryListPage.vue with DataTableLazy in app/javascript/pages/inventories/InventoryListPage.vue
- [ ] T059 [US1] Create InventoryDetailPage.vue with item/location info in app/javascript/pages/inventories/InventoryDetailPage.vue
- [ ] T060 [US1] Create InventorySearchPanel.vue with filters in app/javascript/components/inventories/InventorySearchPanel.vue
- [ ] T061 [US1] Create InventoryByItemView.vue for item-centric view in app/javascript/components/inventories/InventoryByItemView.vue
- [ ] T062 [US1] Create InventoryByLocationView.vue for location-centric view in app/javascript/components/inventories/InventoryByLocationView.vue
- [ ] T063 [US1] Add inventory routes to router in app/javascript/router/index.js
- [ ] T064 [US1] Add inventory menu item to AppSidebar.vue

**Checkpoint**: US1 완료 - 재고 조회 기능 독립적으로 테스트 가능

---

## Phase 4: User Story 2 - 입고 처리 (Priority: P1)

**Goal**: 입고 담당자가 바코드 스캔으로 입고 검수 및 적재 로케이션 확인

**Independent Test**: 입고 예정 품목 스캔 → 입고 확정 → 재고 수량 증가 확인

### Backend Implementation

- [ ] T065 [US2] Create InboundService with receive/putaway/complete methods in app/services/inbound_service.rb
- [ ] T066 [US2] Create LocationRecommender service for putaway suggestions in app/services/location_recommender.rb
- [ ] T067 [US2] Implement Api::V1::InboundsController CRUD in app/controllers/api/v1/inbounds_controller.rb
- [ ] T068 [US2] Implement receive action with barcode validation in app/controllers/api/v1/inbounds_controller.rb
- [ ] T069 [US2] Implement putaway action with location scan in app/controllers/api/v1/inbounds_controller.rb
- [ ] T070 [US2] Implement complete action with inventory update in app/controllers/api/v1/inbounds_controller.rb
- [ ] T071 [US2] Create InboundSerializer and InboundLineSerializer in app/serializers/api/v1/
- [ ] T072 [US2] Create InboundPolicy for receiver role in app/policies/inbound_policy.rb

### Frontend Implementation

- [ ] T073 [US2] Create InboundListPage.vue with status filters in app/javascript/pages/inbounds/InboundListPage.vue
- [ ] T074 [US2] Create InboundDetailPage.vue with line items in app/javascript/pages/inbounds/InboundDetailPage.vue
- [ ] T075 [US2] Create InboundCreatePage.vue for new inbound entry in app/javascript/pages/inbounds/InboundCreatePage.vue
- [ ] T076 [US2] Create InboundReceivePage.vue with barcode scan workflow in app/javascript/pages/inbounds/InboundReceivePage.vue
- [ ] T077 [US2] Create InboundPutawayPage.vue with location recommendation in app/javascript/pages/inbounds/InboundPutawayPage.vue
- [ ] T078 [US2] Create DefectHandlingDialog.vue for defect processing in app/javascript/components/inbounds/DefectHandlingDialog.vue
- [ ] T079 [US2] Add inbound routes to router in app/javascript/router/index.js
- [ ] T080 [US2] Add inbound menu item to AppSidebar.vue

**Checkpoint**: US2 완료 - 입고 처리 기능 독립적으로 테스트 가능

---

## Phase 5: User Story 3 - 출고 피킹 (Priority: P1)

**Goal**: 집품 담당자가 피킹 리스트로 로케이션별 품목을 스캔하여 집품 완료

**Independent Test**: 피킹 리스트대로 스캔 → 집품 완료 → 가용재고 차감 확인

### Backend Implementation

- [ ] T081 [US3] Create OutboundService with allocate/pick methods in app/services/outbound_service.rb
- [ ] T082 [US3] Implement Api::V1::OutboundsController CRUD in app/controllers/api/v1/outbounds_controller.rb
- [ ] T083 [US3] Implement allocate action with inventory reservation in app/controllers/api/v1/outbounds_controller.rb
- [ ] T084 [US3] Implement picking_list action with location sorting in app/controllers/api/v1/outbounds_controller.rb
- [ ] T085 [US3] Implement pick action with barcode validation and mismatch error in app/controllers/api/v1/outbounds_controller.rb
- [ ] T086 [US3] Create OutboundSerializer and OutboundLineSerializer in app/serializers/api/v1/
- [ ] T087 [US3] Create OutboundPolicy for picker role in app/policies/outbound_policy.rb

### Frontend Implementation

- [ ] T088 [US3] Create OutboundListPage.vue with status filters in app/javascript/pages/outbounds/OutboundListPage.vue
- [ ] T089 [US3] Create OutboundDetailPage.vue with line items in app/javascript/pages/outbounds/OutboundDetailPage.vue
- [ ] T090 [US3] Create OutboundCreatePage.vue for new outbound entry in app/javascript/pages/outbounds/OutboundCreatePage.vue
- [ ] T091 [US3] Create PickingPage.vue with barcode scan workflow in app/javascript/pages/outbounds/PickingPage.vue
- [ ] T092 [US3] Create PickingListView.vue with location sequence in app/javascript/components/outbounds/PickingListView.vue
- [ ] T093 [US3] Create ScanMismatchDialog.vue for error handling in app/javascript/components/outbounds/ScanMismatchDialog.vue
- [ ] T094 [US3] Add outbound routes to router in app/javascript/router/index.js
- [ ] T095 [US3] Add outbound menu item to AppSidebar.vue

**Checkpoint**: US3 완료 - 출고 피킹 기능 독립적으로 테스트 가능

---

## Phase 6: User Story 4 - 기초 데이터 관리 (Priority: P2)

**Goal**: 시스템 관리자가 품목, 로케이션, 거래처 정보를 등록/관리

**Independent Test**: 품목/로케이션/거래처 등록 → 조회 → 정보 정확성 확인

### Backend Implementation

- [ ] T096 [US4] Implement Api::V1::ItemsController CRUD with barcode lookup in app/controllers/api/v1/items_controller.rb
- [ ] T097 [US4] Implement Api::V1::LocationsController CRUD with barcode lookup in app/controllers/api/v1/locations_controller.rb
- [ ] T098 [US4] Implement Api::V1::LocationsController#recommend in app/controllers/api/v1/locations_controller.rb
- [ ] T099 [US4] Implement Api::V1::PartnersController CRUD in app/controllers/api/v1/partners_controller.rb
- [ ] T100 [US4] Create ItemSerializer, LocationSerializer, PartnerSerializer in app/serializers/api/v1/
- [ ] T101 [US4] Create ItemPolicy, LocationPolicy, PartnerPolicy for admin role in app/policies/

### Frontend Implementation

- [ ] T102 [US4] Create ItemListPage.vue with DataTableLazy in app/javascript/pages/items/ItemListPage.vue
- [ ] T103 [US4] Create ItemFormPage.vue for create/edit in app/javascript/pages/items/ItemFormPage.vue
- [ ] T104 [US4] Create LocationListPage.vue with zone filters in app/javascript/pages/locations/LocationListPage.vue
- [ ] T105 [US4] Create LocationFormPage.vue with hierarchy builder in app/javascript/pages/locations/LocationFormPage.vue
- [ ] T106 [US4] Create PartnerListPage.vue with type filters in app/javascript/pages/partners/PartnerListPage.vue
- [ ] T107 [US4] Create PartnerFormPage.vue for create/edit in app/javascript/pages/partners/PartnerFormPage.vue
- [ ] T108 [US4] Add master data routes to router in app/javascript/router/index.js
- [ ] T109 [US4] Add master data menu items to AppSidebar.vue

**Checkpoint**: US4 완료 - 기초 데이터 관리 기능 독립적으로 테스트 가능

---

## Phase 7: User Story 5 - 재고 이동 및 조정 (Priority: P2)

**Goal**: 창고 관리자가 로케이션 간 재고 이동 지시 및 실사 후 재고 조정

**Independent Test**: 재고 이동 완료 → 출발/도착 로케이션 재고 변경 확인, 조정 후 이력 확인

### Backend Implementation

- [ ] T110 [US5] Create TransferService with complete method in app/services/transfer_service.rb
- [ ] T111 [US5] Create AdjustmentService with approval workflow in app/services/adjustment_service.rb
- [ ] T112 [US5] Implement Api::V1::TransfersController with create/complete in app/controllers/api/v1/transfers_controller.rb
- [ ] T113 [US5] Implement Api::V1::AdjustmentsController with approve/reject in app/controllers/api/v1/adjustments_controller.rb
- [ ] T114 [US5] Create TransferSerializer and AdjustmentSerializer in app/serializers/api/v1/
- [ ] T115 [US5] Create TransferPolicy and AdjustmentPolicy in app/policies/

### Frontend Implementation

- [ ] T116 [US5] Create TransferListPage.vue with status filters in app/javascript/pages/transfers/TransferListPage.vue
- [ ] T117 [US5] Create TransferCreatePage.vue with location selection in app/javascript/pages/transfers/TransferCreatePage.vue
- [ ] T118 [US5] Create TransferExecutePage.vue with barcode scan in app/javascript/pages/transfers/TransferExecutePage.vue
- [ ] T119 [US5] Create AdjustmentListPage.vue with approval status in app/javascript/pages/adjustments/AdjustmentListPage.vue
- [ ] T120 [US5] Create AdjustmentCreatePage.vue with reason code selection in app/javascript/pages/adjustments/AdjustmentCreatePage.vue
- [ ] T121 [US5] Create ApprovalDialog.vue for manager approval in app/javascript/components/adjustments/ApprovalDialog.vue
- [ ] T122 [US5] Add transfer/adjustment routes to router in app/javascript/router/index.js
- [ ] T123 [US5] Add transfer/adjustment menu items to AppSidebar.vue

**Checkpoint**: US5 완료 - 재고 이동/조정 기능 독립적으로 테스트 가능

---

## Phase 8: User Story 6 - 출하 및 운송장 발행 (Priority: P2)

**Goal**: 포장 담당자가 피킹 완료 상품 포장 및 운송장 발행하여 출고 확정

**Independent Test**: 포장 완료 → 운송장 발행 → 출고 확정 → 재고 최종 차감 확인

### Backend Implementation

- [ ] T124 [US6] Extend OutboundService with pack/ship methods in app/services/outbound_service.rb
- [ ] T125 [US6] Create ShippingService base class in app/services/shipping_service.rb
- [ ] T126 [US6] Create MockShippingAdapter for development in app/services/adapters/mock_shipping_adapter.rb
- [ ] T127 [US6] Implement pack action in Api::V1::OutboundsController in app/controllers/api/v1/outbounds_controller.rb
- [ ] T128 [US6] Implement ship action with tracking number in Api::V1::OutboundsController in app/controllers/api/v1/outbounds_controller.rb
- [ ] T129 [US6] Extend OutboundPolicy for packer role in app/policies/outbound_policy.rb

### Frontend Implementation

- [ ] T130 [US6] Create PackingPage.vue with item checklist in app/javascript/pages/outbounds/PackingPage.vue
- [ ] T131 [US6] Create PackingItemList.vue component in app/javascript/components/outbounds/PackingItemList.vue
- [ ] T132 [US6] Create ShippingDialog.vue with carrier selection in app/javascript/components/outbounds/ShippingDialog.vue
- [ ] T133 [US6] Create TrackingLabelPreview.vue for label display in app/javascript/components/outbounds/TrackingLabelPreview.vue
- [ ] T134 [US6] Update outbound routes for packing/shipping in app/javascript/router/index.js

**Checkpoint**: US6 완료 - 출하/운송장 발행 기능 독립적으로 테스트 가능

---

## Phase 9: User Story 7 - 대시보드 및 KPI 확인 (Priority: P3)

**Goal**: 창고 관리자가 대시보드에서 일일 입/출고 현황, 백로그, KPI 확인

**Independent Test**: 대시보드 접속 → 당일 입고/출고 건수, 미처리 주문 건수 표시 확인

### Backend Implementation

- [ ] T135 [US7] Create DashboardService with aggregation queries in app/services/dashboard_service.rb
- [ ] T136 [US7] Implement Api::V1::DashboardController#index in app/controllers/api/v1/dashboard_controller.rb
- [ ] T137 [US7] Implement inbound_summary and outbound_summary actions in app/controllers/api/v1/dashboard_controller.rb
- [ ] T138 [US7] Create DashboardSerializer in app/serializers/api/v1/dashboard_serializer.rb

### Frontend Implementation

- [ ] T139 [US7] Create DashboardPage.vue with KPI cards in app/javascript/pages/DashboardPage.vue
- [ ] T140 [US7] Create KpiCard.vue component in app/javascript/components/dashboard/KpiCard.vue
- [ ] T141 [US7] Create InboundSummaryWidget.vue in app/javascript/components/dashboard/InboundSummaryWidget.vue
- [ ] T142 [US7] Create OutboundSummaryWidget.vue in app/javascript/components/dashboard/OutboundSummaryWidget.vue
- [ ] T143 [US7] Create LowStockAlertWidget.vue in app/javascript/components/dashboard/LowStockAlertWidget.vue
- [ ] T144 [US7] Create BacklogWidget.vue for pending orders in app/javascript/components/dashboard/BacklogWidget.vue
- [ ] T145 [US7] Set dashboard as default route in app/javascript/router/index.js

**Checkpoint**: US7 완료 - 대시보드 기능 독립적으로 테스트 가능

---

## Phase 10: Polish & Cross-Cutting Concerns

**Purpose**: 전체 시스템 품질 향상 및 마무리

- [ ] T146 [P] Add loading states and error handling to all pages
- [ ] T147 [P] Implement Toast notifications for user feedback in app/javascript/services/notification.js
- [ ] T148 [P] Add responsive styles for handheld devices
- [ ] T149 Optimize N+1 queries with includes/preload in controllers
- [ ] T150 [P] Add database indexes review and optimization
- [ ] T151 Security review: CSRF, XSS, SQL injection prevention
- [ ] T152 [P] Update README.md with setup instructions
- [ ] T153 Run quickstart.md validation to ensure setup works

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: 의존성 없음 - 즉시 시작 가능
- **Phase 2 (Foundational)**: Setup 완료 필요 - 모든 사용자 스토리를 차단
- **Phase 3-9 (User Stories)**: Foundational 완료 필요
  - 사용자 스토리들은 병렬 진행 가능 (팀 인원이 충분할 경우)
  - 또는 우선순위 순서대로 순차 진행 (P1 → P2 → P3)
- **Phase 10 (Polish)**: 원하는 사용자 스토리 완료 후 진행

### User Story Dependencies

| User Story | 의존성 | 비고 |
|------------|--------|------|
| US1 재고 조회 | 없음 | 독립적 |
| US2 입고 처리 | 없음 | 독립적 (US1과 통합 테스트 권장) |
| US3 출고 피킹 | 없음 | 독립적 (US1과 통합 테스트 권장) |
| US4 기초 데이터 | 없음 | 독립적 (US1-3보다 먼저 해도 무방) |
| US5 이동/조정 | 없음 | 독립적 (US1과 통합 테스트 권장) |
| US6 출하/운송장 | US3 피킹 권장 | US3 완료 후 진행 권장 |
| US7 대시보드 | US1-3 권장 | 데이터 있을 때 의미 있음 |

### Within Each User Story

1. Backend Models/Services 먼저
2. Backend Controllers 다음
3. Frontend Pages/Components 마지막
4. 스토리 완료 후 다음 우선순위로

### Parallel Opportunities

- Phase 2의 모든 [P] 태스크는 병렬 실행 가능
- Phase 2 완료 후, US1-US5는 동시 진행 가능
- 각 US 내 [P] 태스크는 병렬 실행 가능

---

## Parallel Example: Phase 2 Foundational

```bash
# 마이그레이션 병렬 생성:
Task: T012 - Create items migration
Task: T013 - Create locations migration
Task: T014 - Create partners migration
Task: T015 - Create inventories migration
Task: T016 - Create inbounds migration
Task: T017 - Create outbounds migration
Task: T018 - Create transfers migration
Task: T019 - Create adjustments migration

# 모델 병렬 구현:
Task: T021 - Implement User model
Task: T022 - Implement Item model
Task: T023 - Implement Location model
Task: T024 - Implement Partner model
```

---

## Implementation Strategy

### MVP First (User Story 1 + 4)

1. Phase 1: Setup 완료
2. Phase 2: Foundational 완료 (필수)
3. Phase 6 (US4): 기초 데이터 관리 (품목/로케이션/거래처 등록)
4. Phase 3 (US1): 재고 조회
5. **STOP and VALIDATE**: US1 독립 테스트
6. 데모 가능한 MVP 완성!

### Incremental Delivery

1. Setup + Foundational → 기반 완료
2. US4 기초 데이터 → 테스트 → 배포
3. US1 재고 조회 → 테스트 → 배포 (MVP!)
4. US2 입고 처리 → 테스트 → 배포
5. US3 출고 피킹 → 테스트 → 배포
6. US5 이동/조정 → 테스트 → 배포
7. US6 출하 → 테스트 → 배포
8. US7 대시보드 → 테스트 → 배포
9. 각 스토리가 독립적 가치 제공

### Parallel Team Strategy

개발자 2명 이상일 경우:

1. 팀 전체: Setup + Foundational 완료
2. 완료 후:
   - 개발자 A: US4 기초 데이터 → US1 재고 조회
   - 개발자 B: US2 입고 처리 → US3 출고 피킹
3. 통합 후 US5-7 진행

---

## Summary

| 항목 | 수량 |
|------|------|
| 총 태스크 | 153 |
| Phase 1 Setup | 9 |
| Phase 2 Foundational | 41 |
| US1 재고 조회 | 14 |
| US2 입고 처리 | 16 |
| US3 출고 피킹 | 15 |
| US4 기초 데이터 | 14 |
| US5 이동/조정 | 14 |
| US6 출하 | 11 |
| US7 대시보드 | 11 |
| Phase 10 Polish | 8 |
| 병렬 가능 태스크 | 58 |

---

## Notes

- [P] 태스크 = 다른 파일, 의존성 없음
- [Story] 라벨 = 특정 사용자 스토리에 매핑
- 각 사용자 스토리는 독립적으로 완료 및 테스트 가능
- 체크포인트에서 스토리 독립 검증
- 태스크 또는 논리적 그룹 완료 후 커밋
- 회피: 모호한 태스크, 동일 파일 충돌, 스토리 간 독립성 저해 의존성
