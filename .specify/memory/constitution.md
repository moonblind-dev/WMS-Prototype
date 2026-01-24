<!--
================================================================================
동기화 영향 보고서
================================================================================
버전 변경: 1.0.0 → 1.0.1 (한국어 전환)
변경 유형: PATCH (문구 변경, 비의미적 개선)

수정된 섹션:
- 모든 영문 헤더 및 용어를 한국어로 변환
- Governance → 거버넌스
- Core Principles → 핵심 원칙
- 기타 영문 표현 한국어화

추가된 섹션: 없음
삭제된 섹션: 없음

템플릿 호환성:
- .specify/templates/plan-template.md ✅ 호환
- .specify/templates/spec-template.md ✅ 호환
- .specify/templates/tasks-template.md ✅ 호환

후속 조치 항목: 없음
================================================================================
-->

# WMS 시스템 개발 기술 표준 헌법

**프로젝트명:** WMS (창고 관리 시스템)
**기반 기술:** Ruby on Rails 7+, Vue 3, PrimeVue, Tailwind CSS

## 비전 및 목표

본 시스템은 창고의 재고 관리, 입/출고 처리, 위치 추적 등의 물류 워크플로우를 디지털화하는
것을 목표로 합니다. 이를 위해 **Rails의 신뢰성**과 **Vue.js의 반응성**,
**PrimeVue의 강력한 데이터 그리드**, **Tailwind의 효율적인 스타일링**을 결합하여
**사용자 경험(UX)과 개발 생산성을 동시에 극대화**합니다.

## 핵심 원칙

### 원칙 1. 기술 스택 준수

모든 개발은 아래 정의된 기술 스택을 준수해야 합니다.

**백엔드:**
- 프레임워크: Ruby on Rails 7.1+ (API 모드 또는 Vite 통합 모드)
- 데이터베이스: PostgreSQL (배포용) / SQLite (개발용)
- API: JSON REST API (Rails `ActiveModel::Serializers` 또는 `Jbuilder` 사용 권장)
- ORM: Active Record
- 검색/페이징: `Ransack` gem (복잡한 검색) 또는 `Kaminari`/`will_paginate` (기본 페이징)

**프론트엔드:**
- 프레임워크: Vue 3 (Composition API `<script setup>` 필수)
- 빌드 도구: Vite (Rails `vite_rails` gem 사용)
- UI 컴포넌트: PrimeVue (v3/v4)
- 스타일링: Tailwind CSS (v3.4+)
- 상태 관리: Pinia (글로벌 상태 관리가 필요한 경우)

**인프라 및 도구:**
- 버전 관리: Git (Git Flow 또는 Github Flow 기반 브랜치 전략)
- 코드 포맷터: RuboCop (Ruby), ESLint + Prettier (JS/Vue)
- 테스트: RSpec (백엔드), Vitest + Vue Test Utils (프론트엔드)

### 원칙 2. 아키텍처 패턴

Rails 앱은 하나의 Git 저장소에서 관리되며, Vite를 통해 프론트엔드 번들링이 이루어집니다.

- **Rails의 역할:** JSON API 서버, 백오피스 레이아웃 제공, 인증/인가, DB 트랜잭션 처리
- **Vue의 역할:** SPA 형태의 UI 렌더링, 상호작용 처리, PrimeVue 컴포넌트 관리

**데이터 통신:**
- 클라이언트 → 서버: `fetch` 또는 `axios`를 사용하여 JSON 데이터 교환
- 실시간: 알림이나 실시간 재고 변경이 필요한 경우 Turbo::Streams 또는 ActionCable
  사용 검토 (초기 범위에서는 폴링 방식 우선 권장)

### 원칙 3. DataTable 지연 로딩 (필수 - 협상 불가)

WMS는 수천~수만 건의 재고 데이터를 다루므로, **모든 데이터 리스트는 반드시 PrimeVue
DataTable의 지연 로딩(서버 사이드 모드)을 사용**해야 합니다.

**규칙 1: 지연 로딩 활성화**
- `:lazy="true"` 및 `:totalRecords` 속성을 필수로 바인딩
- 모든 데이터를 한 번에 로드하는 것 엄격히 금지 (메모리 누수 및 성능 저하 방지)

**규칙 2: 표준 응답 포맷**
Rails API는 다음과 같은 JSON 구조를 응답해야 합니다:
```json
{
  "data": [ ... ],
  "totalRecords": 1050
}
```

**규칙 3: 파라미터 표준화**
- `page`: 0-based 페이지 인덱스 (Rails에서는 +1 처리 필요)
- `rows`: 한 페이지당 행 개수
- `sortField`: 정렬 기준 컬럼명 (예: `sku_code`)
- `sortOrder`: 1 (오름차순), -1 (내림차순)
- `global`: 전체 검색어 (글로벌 필터)

### 원칙 4. Vue Composition API 표준

- 모든 Vue 컴포넌트는 `<script setup lang="ts">` (또는 JS)를 사용
- 로컬 상태(다이얼로그, 폼 입력값)은 Vue `ref`/`reactive`로 관리
- 글로벌 상태(로그인한 창고 ID, 사용자 권한)은 **Pinia Store** 사용

### 원칙 5. 백엔드 컨트롤러 분리

- **API 컨트롤러:** JSON 요청을 처리하고 ActiveRecord 쿼리를 실행하여 응답
- **뷰 컨트롤러:** HTML 레이아웃(메인 앱 진입점)을 렌더링하는 역할만 담당. 로직 미포함

### 원칙 6. 성능 및 인덱싱

- DataTable에 매핑되는 모든 컬럼(검색/정렬 대상)은 데이터베이스 인덱스 추가 필수
- `N+1 쿼리` 문제를 방지하기 위해 `includes`, `joins` 적극 활용
- API 실패 시 적절한 HTTP 상태 코드(400, 401, 404, 500)와 JSON 에러 메시지 반환

### 원칙 7. 동시성 제어

동시 입고/출고 발생 시 재고 데이터 불일치를 방지하기 위해 Rails `pessimistic_locking`
또는 `optimistic_locking`을 적용합니다. 이 원칙은 다음 도메인에 적용됩니다:
- 입고 관리
- 재고 관리
- 출고 관리

## UI/UX 스타일 가이드

### 스타일링 우선순위

1. **PrimeVue 테마:** Aura 기본 테마(또는 지정된 테마)를 사용하여 컴포넌트 기본 디자인 유지
2. **Tailwind CSS:** 레이아웃(패딩, 마진, flex/grid, 색상 톤 등)을 잡는 데 사용
3. **커스텀 CSS:** 위 두 가지로 해결되지 않는 특수한 케이스에만 `scoped` 스타일 사용

### WMS 특화 디자인

- **데이터 밀도:** DataTable의 `size="small"` 옵션을 기본으로 사용하여 행 높이 축소
- **가독성:** 재고 수량, 로케이션 등 숫자 데이터는 고정폭 폰트로 가독성 향상
- **피드백:** 입고/출고 등 중요 작업 수행 시 `Toast` 또는 `Confirm Dialog`로 명시적 피드백

## WMS 도메인 표준

### 입고 관리

**DataTable 헤더 컬럼:** 입고번호, 입고 예정일, 벤더, 컨테이너 번호, PO번호, 상태
**DataTable 상세 컬럼:** 입고라인번호, SKU, 수량, 단위, 작업 상태

### 재고 관리

**DataTable 컬럼:** SKU, 상품명, 현재고, 예비고, 로케이션, 상태

### 출고 관리

**DataTable 헤더 컬럼:** 출고번호, 출고 예정일, 차량번호, 배송 완료일, 상태
**DataTable 상세 컬럼:** 출고라인번호, SKU, 수량, 단위, 작업 상태

### 로케이션 관리

**계층 구조:** 창고(Warehouse) → 구역(Area) → 존(Zone) → 빈(Bin/Cell/Location)
데이터베이스 모델링에 이 구조를 반영합니다.
선택사항: PrimeVue의 `TreeTable` 또는 `Organigram`을 활용하여 로케이션 구조 시각화

### 바코드/QR 스캔

- 모바일/핸드헬드 환경을 고려하여, 입력 필드는 자동 포커스 및 엔터키 제출 가능
- 스캔된 값으로 즉시 DataTable 필터링 및 해당 행 강조(Scroll-into-view) 구현

## 개발 워크플로우

### 브랜치 전략

- `main`/`master`: 배포 가능한 상태
- `develop`: 다음 배포를 위한 개발 통합 브랜치
- `feature/wms-{기능명}`: 기능 개발 브랜치 (예: `feature/wms-inbound-api`)

### 코드 리뷰 체크리스트

모든 Pull Request(PR)는 최소 1인 이상의 코드 리뷰를 거쳐야 합니다.

- [ ] PrimeVue DataTable의 지연 로딩이 올바르게 구현되었는가?
- [ ] Rails API에서 N+1 쿼리 문제는 없는가?
- [ ] Tailwind 클래스 중복 및 불필요한 스타일은 없는가?
- [ ] WMS 비즈니스 로직(재고 계산 등)이 정확한가?

### 커밋 메시지 규칙

```
[타입]: 제목

본문 (선택사항)
```

**타입:**
- `feat`: 새 기능
- `fix`: 버그 수정
- `refactor`: 리팩토링
- `style`: 스타일
- `docs`: 문서

**예시:** `feat: 입고 접수 API에 지연 로딩 지원 추가`

## 초기 설정 가이드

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

## 거버넌스

이 헌법은 모든 개발 관행보다 우선합니다.

**개정 절차:**
1. 변경 제안은 문서화되어야 합니다
2. 팀 승인을 거쳐야 합니다
3. 변경 사항은 팀 전체에 공지되어야 합니다

**준수 사항:**
- 모든 PR/리뷰에서 헌법 준수 여부를 확인해야 합니다
- 복잡성은 정당화되어야 합니다
- 개발자는 이 헌법을 위배하는 코드를 작성해서는 안 됩니다

**버전 관리 정책:**
- MAJOR: 원칙 삭제 또는 호환되지 않는 재정의
- MINOR: 새로운 원칙/섹션 추가 또는 가이드 확장
- PATCH: 설명, 문구, 오타 수정, 비의미적 개선

**버전**: 1.0.1 | **제정일**: 2026-01-24 | **최종 수정일**: 2026-01-24
