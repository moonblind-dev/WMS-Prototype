# Research: WMS 핵심 기능

**Branch**: `001-wms-core` | **Date**: 2026-01-24

## 개요

WMS 핵심 기능 구현을 위한 기술 조사 및 결정 사항을 정리합니다.

---

## 1. 인증 및 권한 관리

### Decision: Devise + Pundit

### Rationale
- **Devise**: Rails 생태계에서 가장 널리 사용되는 인증 솔루션
- **Pundit**: 역할 기반 접근 제어(RBAC)를 위한 간결한 정책 기반 인가 라이브러리
- 이메일/비밀번호 기반 자체 인증 요구사항에 적합

### Alternatives Considered
| 대안 | 장점 | 제외 사유 |
|------|------|----------|
| Rodauth | 모듈화, 보안 | Devise 대비 학습 곡선 |
| JWT 직접 구현 | 경량화 | 세션 관리 복잡성 증가 |
| Doorkeeper (OAuth) | 표준화 | 자체 인증에 과도한 복잡성 |

---

## 2. 검색 및 페이징

### Decision: Ransack + Kaminari

### Rationale
- **Ransack**: 복잡한 검색 조건을 간단한 파라미터로 처리
- **Kaminari**: ActiveRecord와 자연스러운 통합, 커스터마이징 용이
- PrimeVue DataTable의 lazy loading 파라미터와 직접 매핑 가능

### Alternatives Considered
| 대안 | 장점 | 제외 사유 |
|------|------|----------|
| Pagy | 성능 | Ransack과 통합 편의성 낮음 |
| will_paginate | 심플 | 기능 제한적 |
| Elasticsearch | 전문 검색 | 초기 버전에 과도한 인프라 |

---

## 3. 동시성 제어 (재고 트랜잭션)

### Decision: Pessimistic Locking (행 잠금)

### Rationale
- 재고 수량 변경은 충돌 빈도가 높고 정확성이 중요
- `with_lock` 메서드로 간단하게 구현 가능
- 트랜잭션 내에서 SELECT FOR UPDATE 실행

### Implementation Pattern
```ruby
# 재고 변경 시
inventory.with_lock do
  inventory.quantity += delta
  inventory.save!
end
```

### Alternatives Considered
| 대안 | 장점 | 제외 사유 |
|------|------|----------|
| Optimistic Locking | 충돌 적을 때 효율적 | 재고 충돌 시 재시도 로직 복잡 |
| Advisory Locks | 유연성 | 구현 복잡성 |
| Redis 분산 락 | 확장성 | 단일 창고에 과도한 복잡성 |

---

## 4. 로케이션 추천 알고리즘

### Decision: 규칙 기반 추천 (빈 공간 우선)

### Rationale
- 초기 버전에서는 단순한 규칙으로 시작
- 빈 로케이션 → 동일 품목 인접 로케이션 → Fast-mover 구역 순으로 추천
- 향후 AI/ML 기반 최적화로 확장 가능

### Algorithm
1. 불량/검수 구역 제외
2. 빈 로케이션 필터링
3. 로케이션 타입별 우선순위 (Fast-mover > 일반 > 벌크)
4. Zone 기준 정렬

### Alternatives Considered
| 대안 | 장점 | 제외 사유 |
|------|------|----------|
| ML 기반 추천 | 최적화 | 초기 데이터 부족 |
| 회전율 기반 | 효율적 | 충분한 이력 데이터 필요 |

---

## 5. 택배사 연동

### Decision: 어댑터 패턴 + REST API

### Rationale
- 다양한 택배사 API 규격에 대응하기 위한 추상화 계층
- 초기에는 주요 1-2개 택배사만 지원
- 인터페이스 정의 후 택배사별 어댑터 구현

### Architecture
```
ShippingService
├── CJLogisticsAdapter
├── HanjinAdapter
└── LotteAdapter (향후)
```

### Alternatives Considered
| 대안 | 장점 | 제외 사유 |
|------|------|----------|
| 통합 배송 서비스 (Shippo 등) | 단일 API | 한국 택배사 지원 제한 |
| 직접 API 호출 | 단순 | 택배사 추가 시 유지보수 어려움 |

---

## 6. 바코드 스캔 처리

### Decision: 키보드 웨지 방식 + Enter 키 이벤트

### Rationale
- 대부분의 바코드 스캐너가 키보드 입력으로 동작
- 별도 라이브러리 없이 표준 input 이벤트로 처리
- Enter 키 감지 후 다음 필드로 자동 포커스

### Implementation
```vue
<BarcodeInput
  v-model="barcode"
  @scan="handleScan"
  auto-focus
/>
```

### Alternatives Considered
| 대안 | 장점 | 제외 사유 |
|------|------|----------|
| Web USB API | 직접 제어 | 브라우저 호환성 제한 |
| 카메라 기반 | 별도 장비 불필요 | 성능 및 정확도 이슈 |

---

## 7. 상태 관리 (Vue)

### Decision: Pinia

### Rationale
- Vue 3 공식 상태 관리 솔루션
- Composition API와 자연스러운 통합
- DevTools 지원, TypeScript 친화적

### Store 구조
```
stores/
├── auth.js      # 사용자 인증 상태
├── app.js       # 전역 앱 상태 (사이드바, 테마)
└── notification.js  # Toast 알림
```

### Alternatives Considered
| 대안 | 장점 | 제외 사유 |
|------|------|----------|
| Vuex | 레거시 지원 | Vue 3에서 Pinia 권장 |
| Composables only | 경량 | 복잡한 상태에서 관리 어려움 |

---

## 8. API 응답 포맷

### Decision: Constitution 표준 준수

### Rationale
- 헌법 원칙 3에 정의된 표준 응답 포맷 사용
- PrimeVue DataTable lazy loading과 직접 호환

### Format
```json
{
  "data": [...],
  "totalRecords": 1050,
  "meta": {
    "page": 0,
    "rows": 20
  }
}
```

---

## 9. 에러 처리

### Decision: 표준 HTTP 상태 코드 + JSON 에러 응답

### Rationale
- RESTful 원칙 준수
- 프론트엔드에서 일관된 에러 처리 가능

### Format
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "품목 코드가 이미 존재합니다",
    "details": {
      "field": "item_code",
      "value": "SKU-001"
    }
  }
}
```

### HTTP Status Codes
| 상태 | 용도 |
|------|------|
| 200 | 성공 |
| 201 | 생성 성공 |
| 400 | 유효성 검증 실패 |
| 401 | 인증 필요 |
| 403 | 권한 없음 |
| 404 | 리소스 없음 |
| 409 | 충돌 (동시성) |
| 422 | 처리 불가 |
| 500 | 서버 오류 |

---

## 10. 감사 로그 (Audit Trail)

### Decision: PaperTrail gem

### Rationale
- ActiveRecord 모델 변경 자동 추적
- 누가, 언제, 무엇을 변경했는지 기록
- 롤백 기능 지원

### Configuration
```ruby
class Inventory < ApplicationRecord
  has_paper_trail
end
```

### Alternatives Considered
| 대안 | 장점 | 제외 사유 |
|------|------|----------|
| Audited | 유사 기능 | PaperTrail이 더 활발한 유지보수 |
| 직접 구현 | 커스터마이징 | 개발 시간 증가 |

---

## 결론

모든 기술 결정이 완료되었으며, 헌법 원칙과 일치합니다.
다음 단계로 데이터 모델링 및 API 계약 정의를 진행합니다.
