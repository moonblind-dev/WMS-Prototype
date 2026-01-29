

네, 앞서 작성된 **WMS 시스템 개발 기술 표준 헌법** 내용을 `constitution.md` 파일로 저장하기 좋은 형태로 정리해 드립니다.

아래 내용을 복사하여 프로젝트 루트 경로에 `constitution.md` 파일로 저장하시면 됩니다.

```markdown
# WMS 시스템 개발 기술 표준 헌법 (Spec Kit Constitution)

**버전:** 1.0  
**프로젝트명:** WMS (Warehouse Management System)  
**기반 기술:** Ruby on Rails 7+, Vue 3, PrimeVue, Tailwind CSS

---

## 1. 비전 및 목표 (Vision & Goals)

본 시스템은 창고의 재고 관리, 입/출고 처리, 위치 추적 등의 물류 워크플로우를 디지털화하는 것을 목표로 합니다. 이를 위해 **Rails의 신뢰성**과 **Vue.js의 반응성**, **PrimeVue의 강력한 데이터 그리드**, **Tailwind의 효율적인 스타일링**을 결합하여 **사용자 경험(UX)과 개발 생산성을 동시에 극대화**합니다.

---

## 2. 기술 스택 정의 (Tech Stack)

### 2.1 백엔드 (Backend)
- **Framework:** Ruby on Rails 7.1+ (API Mode 또는 Vite 통합 모드)
- **Database:** PostgreSQL (배포용) / SQLite (개발용)
- **API:** JSON REST API (Rails `ActiveModel::Serializers` 또는 `Jbuilder` 사용 권장)
- **ORM:** Active Record
- **검색/페이징:** `Ransack` gem (복잡한 검색) 또는 `Kaminari`/`will_paginate` (기본 페이징)

### 2.2 프론트엔드 (Frontend)
- **Framework:** Vue 3 (Composition API `<script setup>` 필수)
- **Build Tool:** Vite (Rails `vite_rails` gem 사용)
- **UI Component:** PrimeVue (v3/v4)
- **Styling:** Tailwind CSS (v3.4+)
- **State Management:** Pinia (글로벌 상태 관리가 필요한 경우, 예: 로그인 정보, 전역 필터)

### 2.3 인프라 및 도구
- **Version Control:** Git (Git Flow 또는 Github Flow 기반 브랜치 전략)
- **Code Formatter:**
    - Ruby: RuboCop
    - JS/Vue: ESLint + Prettier
- **Testing:**
    - Backend: RSpec
    - Frontend: Vitest + Vue Test Utils (필요시)

---

## 3. 시스템 아키텍처 원칙 (Architecture Principles)

### 3.1 패턴: 모놀리식 내의 마이크로 프론트엔드 (Monolith with Modern Frontend)
Rails 앱은 하나의 Git 저장소에서 관리되며, Vite를 통해 프론트엔드 번들링이 이루어집니다.
- **Rails의 역할:** JSON API 서버, 백오피스 레이아웃 제공, 인증/인가, DB 트랜잭션 처리.
- **Vue의 역할:** SPA(Single Page Application) 형태의 UI 렌더링, 상호작용 처리, PrimeVue 컴포넌트 관리.

### 3.2 데이터 통신 (Data Communication)
- **Client → Server:** `fetch` 또는 `axios`를 사용하여 JSON 데이터 교환.
- **Real-time:** 알림이나 실시간 재고 변경이 필요한 경우 Turbo::Streams 또는 ActionCable 사용 검토 (초기 범위에서는 폴링 방식 우선 권장).

---

## 4. 프론트엔드 개발 표준 (Frontend Standards)

### 4.1 PrimeVue DataTable 필수 사용법
WMS는 수천~수만 건의 재고 데이터를 다루므로, **모든 데이터 리스트는 반드시 PrimeVue DataTable의 Lazy Loading(서버 사이드 모드)을 사용**해야 합니다.

**규칙 1: Lazy Loading 활성화**
- `:lazy="true"` 및 `:totalRecords` 속성을 필수로 바인딩합니다.
- 모든 데이터를 한 번에 로드하는 것(`:value`에 전체 배열 매핑)을 엄격히 금지합니다. (메모리 누수 및 성능 저하 방지)

**규칙 2: 표준 응답 포맷**
Rails API는 다음과 같은 JSON 구조를 응답해야 합니다.
```json
{
  "data": [ ... ],       // 현재 페이지의 데이터 배열
  "totalRecords": 1050  // 전체 데이터 개수 (페이지네이션 계산용)
}
```

**규칙 3: 파라미터 표준화**
DataTable의 `@page`, `@sort`, `@filter` 이벤트를 통해 Rails로 넘어가는 파라미터는 다음과 같이 통일합니다.
- `page`: 0-based 페이지 인덱스 (Rails에서는 +1 처리 필요)
- `rows`: 한 페이지당 행 개수
- `sortField`: 정렬 기준 컬럼명 (예: `sku_code`)
- `sortOrder`: 1 (오름차순), -1 (내림차순)
- `global`: 전체 검색어 (Global Filter)

### 4.2 컴포넌트 구조 (Composition API)
- 모든 Vue 컴포넌트는 `<script setup lang="ts">` (또는 JS)를 사용합니다.
- PrimeVue 컴포넌트(예: `DataTable`, `Column`, `Dialog`, `Toast`)는 전역 등록(`main.js` 혹은 `unplugin-vue-components`)을 통해 매번 import 하지 않고 사용하거나, 명시적 import를 원칙으로 합니다. (팀 규칙에 따름)

### 4.3 상태 관리
- 로컬 상태(예: 다이얼로그 오픈 여부, 폼 입력값)은 Vue `ref`/`reactive`로 관리합니다.
- 글로벌 상태(예: 현재 로그인한 창고 ID, 사용자 권한)은 **Pinia Store**를 사용하여 관리합니다.

---

## 5. 백엔드 개발 표준 (Backend Standards)

### 5.1 컨트롤러 책임 분리
- **API Controller:** JSON 요청을 처리하고 `ActiveRecord` 쿼리를 실행하여 응답합니다.
- **View Controller:** HTML 레이아웃(메인 앱 진입점)을 렌더링하는 역할만 담당합니다. 로직은 포함하지 않습니다.

### 5.2 인덱싱 및 퍼포먼스
- DataTable에 매핑되는 모든 컬럼(검색 대상, 정렬 대상)은 데이터베이스 인덱스가 추가되어야 합니다.
- `N+1 쿼리` 문제를 방지하기 위해 `includes`, `joins`를 적극 활용합니다.

### 5.3 에러 처리
- API는 실패 시 적절한 HTTP 상태 코드(400, 401, 404, 500)와 함께 JSON 형태의 에러 메시지를 반환해야 합니다.
- 프론트엔드에서 이를 catch하여 PrimeVue `Toast` 컴포넌트로 사용자에게 알립니다.

---

## 6. UI/UX 스타일 가이드 (Tailwind + PrimeVue)

### 6.1 스타일링 우선순위
1.  **PrimeVue Theme:** Aura 기본 테마(또는 지정된 테마)를 사용하여 컴포넌트의 기본 디자인을 유지합니다.
2.  **Tailwind CSS:** 레이아웃(패딩, 마진, flex/grid, 색상 톤 등)을 잡는 데 사용합니다.
3.  **Custom CSS:** 위 두 가지로 해결되지 않는 특수한 케이스에만 `scoped` 스타일을 사용합니다.

### 6.2 WMS 특화 디자인
- **데이터 밀도:** WMS는 한 화면에 많은 정보를 보여야 하므로, DataTable의 `size="small"` 옵션을 기본으로 사용하여 행 높이를 줍입니다.
- **가독성:** 재고 수량, 로케이션 등 숫자 데이터는 폰트 조정(고정폭 폰트 등)을 통해 가독성을 높입니다.
- **피드백:** 입고/출고 등 중요 작업 수행 시 `Toast` 또는 `Confirm Dialog`를 통해 명시적인 피드백을 제공합니다.

---

## 7. WMS 도메인별 데이터 처리 표준 (WMS Domain Specifics)

### 7.1 입고 관리 (Inbound Management)
- **DataTable Header 컬럼:** 입고번호, 입고 예정일, 벤더, 컨테이너 번호, PO번호, 상태(Status).
- **DataTable Detail 컬럼:** 입고라인번호, SKU, 수량, 단위, 작업 상태(Status).
- **동시성 제어:** 동시 입고/출고 발생 시 재고 데이터 불일치를 방지하기 위해 Rails `pessimistic_locking` 또는 `optimistic_locking`을 적용합니다.

### 7.2 재고 관리 (Inventory Management)
- **DataTable 컬럼:** SKU, 상품명, 현재고, 예비고, 로케이션(Location), 상태(Status).
- **동시성 제어:** 동시 입고/출고 발생 시 재고 데이터 불일치를 방지하기 위해 Rails `pessimistic_locking` 또는 `optimistic_locking`을 적용합니다.

### 7.3 출고 관리 (Outbound Management)
- **DataTable Header 컬럼:** 출고번호, 출고 예정일, 차량번호, 배송 완료일, 상태(Status).
- **DataTable Detail 컬럼:** 출고라인번호, SKU, 수량, 단위, 작업 상태(Status).
- **동시성 제어:** 동시 입고/출고 발생 시 재고 데이터 불일치를 방지하기 위해 Rails `pessimistic_locking` 또는 `optimistic_locking`을 적용합니다.

### 7.4 로케이션 관리 (Location)
- **계층 구조:** Warehouse -> Area -> Zone -> Bin (Cell/Location) 구조를 데이터베이스 모델링에 반영합니다.
- **시각화:** (선택사항) PrimeVue의 `TreeTable` 또는 `Organigram`을 활용하여 로케이션 구조를 시각화할 수 있습니다.

### 7.5 바코드/QR 스캔 (Barcode/QR)
- 모바일/핸드헬드 환경을 고려하여, 입력 필드(input)은 자동 포커스 및 엔터키 제출이 가능해야 합니다.
- 스캔된 값으로 즉시 DataTable 필터링 및 해당 행 강조(Scroll-into-view) 기능을 구현합니다.

---

## 8. 개발 워크플로우 및 컨벤션 (Workflow)

### 8.1 브랜치 전략
- `main`/`master`: 배포 가능한 상태
- `develop`: 다음 배포를 위한 개발 통합 브랜치
- `feature/wms-{기능명}`: 기능 개발 브랜치 (예: `feature/wms-inbound-api`)

### 8.2 코드 리뷰
- 모든 Pull Request(PR)는 최소 1인 이상의 코드 리뷰를 거쳐야 합니다.
- 리뷰 체크리스트:
    - PrimeVue DataTable의 Lazy Loading이 올바르게 구현되었는가?
    - Rails API에서 N+1 쿼리 문제는 없는가?
    - Tailwind 클래스 중복 및 불필요한 스타일은 없는가?
    - WMS 비즈니스 로직(재고 계산 등)이 정확한가?

### 8.3 커밋 메시지 규칙 (Commitlint)
커밋 메시지는 다음 형식을 따릅니다:
```
[type]: subject

body (optional)
```
- type: `feat` (새 기능), `fix` (버그 수정), `refactor` (리팩토링), `style` (스타일), `docs` (문서)
- 예: `feat: add inbound receipt API with lazy loading support`

---

## 9. 부록: 초기 설정 가이드 (Appendix)

개발 환경 설정 시 다음 명령어를 기준으로 합니다.

```bash
# Rails 프로젝트 생성 (API 모드 예시)
rails new my_wms --api --database=postgresql

# Vite 및 Vue 설치
bundle add vite_rails
rails vite:install

# 필요 패키지 설치
npm install vue primevue @primevue/themes primeicons pinia
npm install -D tailwindcss postcss autoprefixer
npx tailwindcss init -p
```

---

이 문서는 프로젝트의 진행에 따라 업데이트될 수 있으며, 변경 사항은 팀 전체에 공지되어야 합니다. 개발자는 이 헌법을 위배하는 코드를 작성해서는 안 됩니다.
```