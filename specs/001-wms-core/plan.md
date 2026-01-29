# Implementation Plan: WMS 핵심 기능

**Branch**: `001-wms-core` | **Date**: 2026-01-24 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-wms-core/spec.md`

## Summary

WMS(창고 관리 시스템) 핵심 기능 구현 계획입니다. 기초 데이터 관리(품목, 로케이션, 거래처),
입고 관리, 재고 관리, 출고 관리(피킹/포장/출하), 대시보드 및 리포트 기능을 포함합니다.
Rails 7.1+ 백엔드와 Vue 3 + PrimeVue 프론트엔드로 구현하며, 바코드 스캔 기반의
창고 작업 워크플로우를 지원합니다.

## Technical Context

**Language/Version**: Ruby 3.2+, JavaScript (ES2022+)
**Primary Dependencies**:
- Backend: Ruby on Rails 7.1+, ActiveModel::Serializers, Ransack, Kaminari, Devise
- Frontend: Vue 3, PrimeVue 4, Pinia, Tailwind CSS 3.4+, Vite
**Storage**: PostgreSQL (배포) / SQLite (개발)
**Testing**: RSpec (백엔드), Vitest + Vue Test Utils (프론트엔드)
**Target Platform**: 웹 브라우저 (데스크톱/핸드헬드 단말기)
**Project Type**: Web application (Rails + Vue SPA)
**Performance Goals**:
- API 응답 2초 이내
- 100명 동시 사용자 지원
- 재고 불일치율 0.1% 미만
**Constraints**:
- 단일 창고 지원 (다중 창고는 향후 확장)
- 오프라인 저장 미지원 (연결 복구 대기)
**Scale/Scope**:
- 9개 핵심 엔티티
- 33개 기능 요구사항
- 7개 사용자 스토리

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| 원칙 | 상태 | 검증 내용 |
|------|------|-----------|
| 원칙 1. 기술 스택 준수 | ✅ PASS | Rails 7.1+, Vue 3, PrimeVue, Tailwind CSS 사용 |
| 원칙 2. 아키텍처 패턴 | ✅ PASS | Rails API + Vue SPA 구조 |
| 원칙 3. DataTable 지연 로딩 | ✅ PASS | 모든 목록 화면에 lazy loading 적용 예정 |
| 원칙 4. Vue Composition API | ✅ PASS | `<script setup>` 사용, Pinia 상태 관리 |
| 원칙 5. 백엔드 컨트롤러 분리 | ✅ PASS | API 컨트롤러와 뷰 컨트롤러 분리 |
| 원칙 6. 성능 및 인덱싱 | ✅ PASS | 검색/정렬 컬럼 인덱스, N+1 방지 |
| 원칙 7. 동시성 제어 | ✅ PASS | 재고 트랜잭션에 락킹 적용 |

## Project Structure

### Documentation (this feature)

```text
specs/001-wms-core/
├── plan.md              # 이 파일
├── research.md          # Phase 0 연구 결과
├── data-model.md        # Phase 1 데이터 모델
├── quickstart.md        # Phase 1 빠른 시작 가이드
├── contracts/           # Phase 1 API 계약
│   └── api-v1.yaml      # OpenAPI 3.0 스펙
└── tasks.md             # Phase 2 태스크 (별도 명령)
```

### Source Code (repository root)

```text
# Rails + Vue 웹 애플리케이션 구조

app/
├── controllers/
│   ├── api/
│   │   └── v1/
│   │       ├── items_controller.rb
│   │       ├── locations_controller.rb
│   │       ├── partners_controller.rb
│   │       ├── inventories_controller.rb
│   │       ├── inbounds_controller.rb
│   │       ├── outbounds_controller.rb
│   │       ├── transfers_controller.rb
│   │       ├── adjustments_controller.rb
│   │       ├── dashboard_controller.rb
│   │       └── sessions_controller.rb
│   └── application_controller.rb
├── models/
│   ├── item.rb
│   ├── location.rb
│   ├── partner.rb
│   ├── inventory.rb
│   ├── inbound.rb
│   ├── inbound_line.rb
│   ├── outbound.rb
│   ├── outbound_line.rb
│   ├── transfer.rb
│   ├── adjustment.rb
│   └── user.rb
├── serializers/
│   └── api/v1/
└── services/
    ├── inventory_service.rb
    ├── inbound_service.rb
    ├── outbound_service.rb
    └── location_recommender.rb

app/javascript/
├── entrypoints/
│   └── application.js
├── components/
│   ├── layout/
│   │   ├── AppSidebar.vue
│   │   ├── AppTopbar.vue
│   │   └── AppLayout.vue
│   ├── common/
│   │   ├── DataTableLazy.vue
│   │   ├── BarcodeInput.vue
│   │   └── SearchPanel.vue
│   ├── items/
│   ├── locations/
│   ├── partners/
│   ├── inventories/
│   ├── inbounds/
│   ├── outbounds/
│   └── dashboard/
├── pages/
│   ├── DashboardPage.vue
│   ├── items/
│   ├── locations/
│   ├── partners/
│   ├── inventories/
│   ├── inbounds/
│   └── outbounds/
├── stores/
│   ├── auth.js
│   └── app.js
├── services/
│   └── api.js
└── router/
    └── index.js

db/
├── migrate/
└── seeds.rb

spec/
├── models/
├── requests/
│   └── api/v1/
├── services/
└── factories/

config/
├── routes.rb
└── initializers/
```

**Structure Decision**: Rails 모놀리식 구조에 Vite를 통한 Vue 3 SPA 통합.
백엔드는 JSON API를 제공하고, 프론트엔드는 app/javascript 디렉토리에서 Vue 컴포넌트로 구성.

## Complexity Tracking

> 헌법 위반 사항 없음 - 모든 원칙 준수

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| N/A | - | - |

---

## Phase Status

| Phase | 상태 | 완료일 | 산출물 |
|-------|------|--------|--------|
| Phase 0: Research | ✅ 완료 | 2026-01-24 | [research.md](./research.md) |
| Phase 1: Design | ✅ 완료 | 2026-01-25 | data-model.md, api-v1.yaml, quickstart.md |
| Phase 2: Tasks | ✅ 완료 | 2026-01-25 | [tasks.md](./tasks.md) |
| Phase 3: Implementation | ⏳ 대기 | - | `/speckit.implement` 명령 실행 필요 |

---

## Phase 1 Artifacts Summary

### Data Model ([data-model.md](./data-model.md))

11개 엔티티 정의 완료:

| 엔티티 | 설명 | 주요 속성 |
|--------|------|----------|
| User | 사용자/인증 | email, name, role (admin/manager/receiver/picker/packer) |
| Item | 품목 마스터 | item_code, barcode, name, unit, safety_stock |
| Location | 로케이션 | zone/aisle/rack/level/bin, location_type |
| Partner | 거래처 | partner_type (supplier/customer/both), name |
| Inventory | 재고 | item_id, location_id, quantity, allocated_quantity, status |
| Inbound | 입고 헤더 | inbound_number, partner_id, status, expected_date |
| InboundLine | 입고 상세 | item_id, expected_quantity, received_quantity, location_id |
| Outbound | 출고 헤더 | outbound_number, partner_id, status, tracking_number |
| OutboundLine | 출고 상세 | item_id, ordered_quantity, picked_quantity, pick_sequence |
| Transfer | 재고 이동 | from_location_id, to_location_id, quantity |
| Adjustment | 재고 조정 | adjustment_quantity, reason_code, requires_approval |

### API Contract ([contracts/api-v1.yaml](./contracts/api-v1.yaml))

OpenAPI 3.0 스펙 정의 완료:

| 영역 | 엔드포인트 수 | 주요 기능 |
|------|--------------|----------|
| Auth | 3 | 로그인, 로그아웃, 현재 사용자 조회 |
| Items | 5 | CRUD, 바코드 조회 |
| Locations | 5 | CRUD, 바코드 조회, 로케이션 추천 |
| Partners | 4 | CRUD |
| Inventories | 5 | 목록, 상세, 품목별, 로케이션별, 안전재고 미달 |
| Inbounds | 6 | CRUD, 입고 실행, 적재, 완료 |
| Outbounds | 8 | CRUD, 할당, 피킹리스트, 피킹, 포장, 출하 |
| Transfers | 3 | 목록, 생성, 완료 |
| Adjustments | 4 | 목록, 생성, 승인, 반려 |
| Dashboard | 3 | 메인, 입고 요약, 출고 요약 |

### Quick Start Guide ([quickstart.md](./quickstart.md))

프로젝트 설정 가이드 포함:
- Rails 7.1+ 프로젝트 생성
- Vite + Vue 3 설정
- Devise 인증 설정
- PrimeVue + Tailwind CSS 설정
- DataTableLazy 컴포넌트 예시
- API 컨트롤러 기본 구조
- RSpec 테스트 설정

---

## Next Steps

1. **`/speckit.tasks`** 명령으로 구현 태스크 생성
2. **`/speckit.implement`** 명령으로 구현 시작
3. 또는 직접 quickstart.md 가이드에 따라 프로젝트 설정 후 구현
