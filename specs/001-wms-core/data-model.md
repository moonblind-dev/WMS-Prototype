# Data Model: WMS 핵심 기능

**Branch**: `001-wms-core` | **Date**: 2026-01-24 | **Spec**: [spec.md](./spec.md)

## Overview

WMS 핵심 기능을 위한 데이터 모델입니다. 9개의 핵심 엔티티와 관계를 정의합니다.

## Entity Relationship Diagram

```
┌─────────────┐       ┌──────────────┐       ┌─────────────┐
│    User     │       │   Partner    │       │    Item     │
└─────────────┘       └──────────────┘       └─────────────┘
       │                     │                      │
       │                     │                      │
       ▼                     ▼                      ▼
┌─────────────┐       ┌──────────────┐       ┌─────────────┐
│  Inbound    │◄──────│InboundLine   │──────►│  Inventory  │
│  (Header)   │       │  (Detail)    │       │             │
└─────────────┘       └──────────────┘       └─────────────┘
                                                    │
                                                    ▲
┌─────────────┐       ┌──────────────┐              │
│  Outbound   │◄──────│OutboundLine  │──────────────┤
│  (Header)   │       │  (Detail)    │              │
└─────────────┘       └──────────────┘              │
                                                    │
┌─────────────┐       ┌──────────────┐              │
│  Transfer   │───────►│  Location    │◄─────────────┘
└─────────────┘       └──────────────┘
       │
       ▼
┌─────────────┐
│ Adjustment  │
└─────────────┘
```

---

## Entities

### 1. User (사용자)

시스템 사용자 정보 및 인증/인가를 위한 엔티티

| 컬럼명 | 타입 | 필수 | 설명 | 인덱스 |
|--------|------|------|------|--------|
| id | bigint | Y | PK | PK |
| email | string(255) | Y | 로그인 이메일 (고유) | UNIQUE |
| encrypted_password | string(255) | Y | Devise 암호화 비밀번호 | - |
| name | string(100) | Y | 사용자 이름 | - |
| role | enum | Y | 역할 (admin, manager, receiver, picker, packer) | INDEX |
| active | boolean | Y | 활성화 여부, default: true | - |
| reset_password_token | string | N | Devise 비밀번호 재설정 토큰 | UNIQUE |
| reset_password_sent_at | datetime | N | 비밀번호 재설정 토큰 발송 시간 | - |
| remember_created_at | datetime | N | Devise remember me 생성 시간 | - |
| current_sign_in_at | datetime | N | 현재 로그인 시간 | - |
| last_sign_in_at | datetime | N | 마지막 로그인 시간 | - |
| current_sign_in_ip | string | N | 현재 로그인 IP | - |
| last_sign_in_ip | string | N | 마지막 로그인 IP | - |
| sign_in_count | integer | Y | 로그인 횟수, default: 0 | - |
| created_at | datetime | Y | 생성일시 | - |
| updated_at | datetime | Y | 수정일시 | - |

**역할(role) enum 값:**
- `admin`: 시스템 관리자 - 모든 기능 접근
- `manager`: 창고 관리자 - 재고 조정 승인, 리포트 조회
- `receiver`: 입고 담당자 - 입고 처리
- `picker`: 집품 담당자 - 피킹 작업
- `packer`: 포장 담당자 - 포장 및 출하

---

### 2. Item (품목/SKU)

창고에서 관리하는 상품 마스터

| 컬럼명 | 타입 | 필수 | 설명 | 인덱스 |
|--------|------|------|------|--------|
| id | bigint | Y | PK | PK |
| item_code | string(50) | Y | 품목 코드 (고유) | UNIQUE |
| barcode | string(50) | N | 바코드 번호 | INDEX |
| name | string(200) | Y | 품목명 | INDEX |
| specification | string(200) | N | 규격 | - |
| unit | string(20) | Y | 단위 (EA, BOX, SET 등) | - |
| brand | string(100) | N | 브랜드명 | INDEX |
| category | string(100) | N | 카테고리 | INDEX |
| width | decimal(10,2) | N | 가로 (cm) | - |
| height | decimal(10,2) | N | 세로 (cm) | - |
| depth | decimal(10,2) | N | 높이 (cm) | - |
| weight | decimal(10,3) | N | 무게 (kg) | - |
| unit_price | decimal(15,2) | N | 단가 | - |
| safety_stock | integer | N | 안전재고 수량, default: 0 | - |
| location_type | enum | N | 적합 로케이션 타입 (general, fast_mover, bulk) | - |
| active | boolean | Y | 활성화 여부, default: true | INDEX |
| created_at | datetime | Y | 생성일시 | - |
| updated_at | datetime | Y | 수정일시 | - |

---

### 3. Location (로케이션)

창고 내 물리적 저장 위치

| 컬럼명 | 타입 | 필수 | 설명 | 인덱스 |
|--------|------|------|------|--------|
| id | bigint | Y | PK | PK |
| location_code | string(50) | Y | 로케이션 코드 (고유) | UNIQUE |
| barcode | string(50) | Y | 로케이션 바코드 (고유) | UNIQUE |
| zone | string(20) | Y | 존 (A, B, C...) | INDEX |
| aisle | string(10) | N | 통로 번호 | INDEX |
| rack | string(10) | N | 랙 번호 | - |
| level | string(10) | N | 단 번호 | - |
| bin | string(10) | N | 빈 번호 | - |
| location_type | enum | Y | 로케이션 타입, default: general | INDEX |
| max_capacity | integer | N | 최대 적재 수량 | - |
| current_weight | decimal(10,3) | N | 현재 적재 무게 (kg) | - |
| max_weight | decimal(10,3) | N | 최대 적재 무게 (kg) | - |
| active | boolean | Y | 활성화 여부, default: true | INDEX |
| created_at | datetime | Y | 생성일시 | - |
| updated_at | datetime | Y | 수정일시 | - |

**로케이션 타입(location_type) enum 값:**
- `general`: 일반 보관 구역
- `fast_mover`: 회전율 높은 품목 구역 (피킹 영역)
- `bulk`: 벌크/대용량 보관 구역
- `defect`: 불량품 보관 구역
- `inspection`: 검수 대기 구역

**로케이션 코드 규칙:** `{zone}-{aisle}-{rack}-{level}-{bin}` (예: A-01-02-03-04)

---

### 4. Partner (거래처)

공급사(입고) 및 고객(출고) 정보

| 컬럼명 | 타입 | 필수 | 설명 | 인덱스 |
|--------|------|------|------|--------|
| id | bigint | Y | PK | PK |
| partner_code | string(50) | Y | 거래처 코드 (고유) | UNIQUE |
| partner_type | enum | Y | 거래처 구분 | INDEX |
| name | string(200) | Y | 상호명 | INDEX |
| business_number | string(20) | N | 사업자등록번호 | - |
| contact_name | string(100) | N | 담당자명 | - |
| contact_phone | string(20) | N | 담당자 연락처 | - |
| contact_email | string(255) | N | 담당자 이메일 | - |
| address | string(500) | N | 주소 | - |
| postal_code | string(10) | N | 우편번호 | - |
| shipping_method | string(50) | N | 기본 배송 방법 | - |
| notes | text | N | 비고 | - |
| active | boolean | Y | 활성화 여부, default: true | INDEX |
| created_at | datetime | Y | 생성일시 | - |
| updated_at | datetime | Y | 수정일시 | - |

**거래처 구분(partner_type) enum 값:**
- `supplier`: 공급사 (입고 발생처)
- `customer`: 고객 (출고 도착처)
- `both`: 공급사 겸 고객

---

### 5. Inventory (재고)

특정 로케이션의 특정 품목 재고

| 컬럼명 | 타입 | 필수 | 설명 | 인덱스 |
|--------|------|------|------|--------|
| id | bigint | Y | PK | PK |
| item_id | bigint | Y | FK → Item | INDEX |
| location_id | bigint | Y | FK → Location | INDEX |
| quantity | integer | Y | 현재고 수량, default: 0 | - |
| allocated_quantity | integer | Y | 출고 예정(할당) 수량, default: 0 | - |
| lot_number | string(50) | N | 로트 번호 | INDEX |
| expiry_date | date | N | 유효기한 | INDEX |
| status | enum | Y | 재고 상태, default: available | INDEX |
| lock_version | integer | Y | 낙관적 락 버전, default: 0 | - |
| created_at | datetime | Y | 생성일시 | - |
| updated_at | datetime | Y | 수정일시 | INDEX |

**복합 인덱스:** `(item_id, location_id, lot_number)` - UNIQUE

**재고 상태(status) enum 값:**
- `available`: 정상 가용
- `reserved`: 출고 예약됨
- `hold`: 보류 (품질 검사 등)
- `damaged`: 불량

**계산 필드:**
- `available_quantity` = `quantity` - `allocated_quantity` (가용재고)

---

### 6. Inbound (입고 헤더)

입고 트랜잭션 헤더 정보

| 컬럼명 | 타입 | 필수 | 설명 | 인덱스 |
|--------|------|------|------|--------|
| id | bigint | Y | PK | PK |
| inbound_number | string(30) | Y | 입고 번호 (고유) | UNIQUE |
| partner_id | bigint | Y | FK → Partner (공급사) | INDEX |
| po_number | string(50) | N | 발주 번호 | INDEX |
| container_number | string(50) | N | 컨테이너 번호 | - |
| expected_date | date | Y | 입고 예정일 | INDEX |
| received_date | date | N | 실제 입고일 | INDEX |
| status | enum | Y | 입고 상태, default: scheduled | INDEX |
| total_lines | integer | Y | 총 라인 수, default: 0 | - |
| total_quantity | integer | Y | 총 예정 수량, default: 0 | - |
| received_quantity | integer | Y | 실 입고 수량, default: 0 | - |
| notes | text | N | 비고 | - |
| created_by | bigint | N | FK → User (등록자) | - |
| updated_by | bigint | N | FK → User (수정자) | - |
| created_at | datetime | Y | 생성일시 | INDEX |
| updated_at | datetime | Y | 수정일시 | - |

**입고 상태(status) enum 값:**
- `scheduled`: 입고 예정
- `arrived`: 도착 (입고 대기)
- `receiving`: 입고 진행 중
- `completed`: 입고 완료
- `cancelled`: 취소됨

---

### 7. InboundLine (입고 상세)

입고 품목별 상세 정보

| 컬럼명 | 타입 | 필수 | 설명 | 인덱스 |
|--------|------|------|------|--------|
| id | bigint | Y | PK | PK |
| inbound_id | bigint | Y | FK → Inbound | INDEX |
| line_number | integer | Y | 라인 번호 | - |
| item_id | bigint | Y | FK → Item | INDEX |
| expected_quantity | integer | Y | 예정 수량 | - |
| received_quantity | integer | Y | 실 입고 수량, default: 0 | - |
| defect_quantity | integer | Y | 불량 수량, default: 0 | - |
| location_id | bigint | N | FK → Location (적재 위치) | INDEX |
| lot_number | string(50) | N | 로트 번호 | - |
| expiry_date | date | N | 유효기한 | - |
| status | enum | Y | 라인 상태, default: pending | INDEX |
| notes | text | N | 비고 (차이 사유 등) | - |
| created_at | datetime | Y | 생성일시 | - |
| updated_at | datetime | Y | 수정일시 | - |

**라인 상태(status) enum 값:**
- `pending`: 대기
- `receiving`: 입고 중
- `putaway`: 적재 대기
- `completed`: 완료
- `cancelled`: 취소

---

### 8. Outbound (출고 헤더)

출고 트랜잭션 헤더 정보

| 컬럼명 | 타입 | 필수 | 설명 | 인덱스 |
|--------|------|------|------|--------|
| id | bigint | Y | PK | PK |
| outbound_number | string(30) | Y | 출고 번호 (고유) | UNIQUE |
| partner_id | bigint | Y | FK → Partner (고객) | INDEX |
| order_number | string(50) | N | 외부 주문 번호 | INDEX |
| expected_date | date | Y | 출고 예정일 | INDEX |
| shipped_date | date | N | 실제 출하일 | INDEX |
| status | enum | Y | 출고 상태, default: received | INDEX |
| priority | integer | Y | 우선순위, default: 5 | INDEX |
| total_lines | integer | Y | 총 라인 수, default: 0 | - |
| total_quantity | integer | Y | 총 예정 수량, default: 0 | - |
| picked_quantity | integer | Y | 피킹 완료 수량, default: 0 | - |
| tracking_number | string(50) | N | 운송장 번호 | INDEX |
| carrier | string(50) | N | 택배사 | - |
| shipping_address | text | N | 배송 주소 | - |
| notes | text | N | 비고 | - |
| created_by | bigint | N | FK → User (등록자) | - |
| updated_by | bigint | N | FK → User (수정자) | - |
| created_at | datetime | Y | 생성일시 | INDEX |
| updated_at | datetime | Y | 수정일시 | - |

**출고 상태(status) enum 값:**
- `received`: 주문 접수
- `allocated`: 재고 할당 완료
- `picking`: 피킹 진행 중
- `picked`: 피킹 완료
- `packing`: 포장 진행 중
- `packed`: 포장 완료
- `shipped`: 출하 완료
- `cancelled`: 취소됨

---

### 9. OutboundLine (출고 상세)

출고 품목별 상세 정보

| 컬럼명 | 타입 | 필수 | 설명 | 인덱스 |
|--------|------|------|------|--------|
| id | bigint | Y | PK | PK |
| outbound_id | bigint | Y | FK → Outbound | INDEX |
| line_number | integer | Y | 라인 번호 | - |
| item_id | bigint | Y | FK → Item | INDEX |
| ordered_quantity | integer | Y | 주문 수량 | - |
| allocated_quantity | integer | Y | 할당 수량, default: 0 | - |
| picked_quantity | integer | Y | 피킹 수량, default: 0 | - |
| location_id | bigint | N | FK → Location (피킹 위치) | INDEX |
| lot_number | string(50) | N | 로트 번호 | - |
| status | enum | Y | 라인 상태, default: pending | INDEX |
| pick_sequence | integer | N | 피킹 순서 | INDEX |
| notes | text | N | 비고 | - |
| created_at | datetime | Y | 생성일시 | - |
| updated_at | datetime | Y | 수정일시 | - |

**라인 상태(status) enum 값:**
- `pending`: 대기
- `allocated`: 할당 완료
- `picking`: 피킹 중
- `picked`: 피킹 완료
- `short`: 부족 (부분 피킹)
- `cancelled`: 취소

---

### 10. Transfer (재고 이동)

로케이션 간 재고 이동 트랜잭션

| 컬럼명 | 타입 | 필수 | 설명 | 인덱스 |
|--------|------|------|------|--------|
| id | bigint | Y | PK | PK |
| transfer_number | string(30) | Y | 이동 번호 (고유) | UNIQUE |
| item_id | bigint | Y | FK → Item | INDEX |
| from_location_id | bigint | Y | FK → Location (출발) | INDEX |
| to_location_id | bigint | Y | FK → Location (도착) | INDEX |
| quantity | integer | Y | 이동 수량 | - |
| lot_number | string(50) | N | 로트 번호 | - |
| status | enum | Y | 이동 상태, default: pending | INDEX |
| reason | string(200) | N | 이동 사유 | - |
| requested_by | bigint | N | FK → User (요청자) | - |
| completed_by | bigint | N | FK → User (완료자) | - |
| requested_at | datetime | Y | 요청 일시 | INDEX |
| completed_at | datetime | N | 완료 일시 | - |
| created_at | datetime | Y | 생성일시 | - |
| updated_at | datetime | Y | 수정일시 | - |

**이동 상태(status) enum 값:**
- `pending`: 이동 지시됨
- `in_progress`: 이동 중
- `completed`: 이동 완료
- `cancelled`: 취소됨

---

### 11. Adjustment (재고 조정)

실사 후 재고 차이 조정

| 컬럼명 | 타입 | 필수 | 설명 | 인덱스 |
|--------|------|------|------|--------|
| id | bigint | Y | PK | PK |
| adjustment_number | string(30) | Y | 조정 번호 (고유) | UNIQUE |
| item_id | bigint | Y | FK → Item | INDEX |
| location_id | bigint | Y | FK → Location | INDEX |
| before_quantity | integer | Y | 조정 전 수량 | - |
| adjustment_quantity | integer | Y | 조정 수량 (+/-) | - |
| after_quantity | integer | Y | 조정 후 수량 | - |
| lot_number | string(50) | N | 로트 번호 | - |
| reason_code | enum | Y | 조정 사유 코드 | INDEX |
| reason_detail | text | N | 상세 사유 | - |
| unit_price | decimal(15,2) | N | 조정 품목 단가 | - |
| total_value | decimal(15,2) | N | 조정 총 금액 | - |
| status | enum | Y | 조정 상태, default: pending | INDEX |
| requires_approval | boolean | Y | 승인 필요 여부, default: false | INDEX |
| requested_by | bigint | Y | FK → User (요청자) | INDEX |
| approved_by | bigint | N | FK → User (승인자) | - |
| approved_at | datetime | N | 승인 일시 | - |
| created_at | datetime | Y | 생성일시 | INDEX |
| updated_at | datetime | Y | 수정일시 | - |

**조정 사유(reason_code) enum 값:**
- `physical_count`: 실사 결과
- `damage`: 파손/불량
- `theft`: 분실/도난
- `expiry`: 유효기간 만료
- `system_error`: 시스템 오류 정정
- `other`: 기타

**조정 상태(status) enum 값:**
- `pending`: 승인 대기
- `approved`: 승인됨
- `rejected`: 반려됨
- `completed`: 조정 완료

**비즈니스 규칙:**
- `|total_value|` >= 1,000,000원 이면 `requires_approval` = true

---

## Relationships Summary

| 관계 | 설명 |
|------|------|
| User → Inbound/Outbound | 등록자/수정자 기록 |
| Partner → Inbound | 1:N (공급사별 입고) |
| Partner → Outbound | 1:N (고객별 출고) |
| Item → Inventory | 1:N (품목별 재고) |
| Location → Inventory | 1:N (로케이션별 재고) |
| Inbound → InboundLine | 1:N (입고 상세) |
| Outbound → OutboundLine | 1:N (출고 상세) |
| Item → InboundLine | 1:N (품목별 입고 이력) |
| Item → OutboundLine | 1:N (품목별 출고 이력) |
| Inventory → Transfer | 재고 이동 발생 |
| Inventory → Adjustment | 재고 조정 발생 |

---

## Database Indices

### 성능 핵심 인덱스

```ruby
# Inventory 조회 최적화
add_index :inventories, [:item_id, :location_id], unique: true
add_index :inventories, [:item_id, :status]
add_index :inventories, :updated_at

# 입고 조회 최적화
add_index :inbounds, [:status, :expected_date]
add_index :inbound_lines, [:inbound_id, :status]

# 출고 조회 최적화
add_index :outbounds, [:status, :expected_date]
add_index :outbound_lines, [:outbound_id, :status]
add_index :outbound_lines, :pick_sequence

# 품목 검색 최적화
add_index :items, :name, using: :gin, opclass: :gin_trgm_ops  # Full-text search
```

---

## Audit Trail (PaperTrail)

다음 모델에 변경 이력 추적 적용:

- Inventory (재고 변동 추적)
- Inbound / InboundLine (입고 이력)
- Outbound / OutboundLine (출고 이력)
- Transfer (이동 이력)
- Adjustment (조정 이력)

```ruby
class Inventory < ApplicationRecord
  has_paper_trail
end
```

---

## Concurrency Control

### Pessimistic Locking (재고 트랜잭션)

```ruby
# 재고 변경 시 행 단위 잠금
inventory = Inventory.lock.find_by(item_id: item_id, location_id: location_id)
inventory.with_lock do
  inventory.quantity += delta
  inventory.save!
end
```

### Optimistic Locking (일반 CRUD)

```ruby
class Inventory < ApplicationRecord
  # lock_version 컬럼 사용
  self.locking_column = :lock_version
end
```
