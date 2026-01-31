<template>
  <div class="inventory-adjustment">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">재고 조정</h1>
      <Button
        label="목록으로"
        icon="pi pi-list"
        severity="secondary"
        @click="goToList"
      />
    </div>

    <!-- 단계 표시 -->
    <div class="card mb-4">
      <div class="flex items-center justify-between mb-4">
        <div class="flex items-center gap-2">
          <div :class="['step-badge', step >= 1 ? 'active' : '']">1</div>
          <span class="font-semibold">로케이션</span>
        </div>
        <i class="pi pi-arrow-right text-gray-400"></i>
        <div class="flex items-center gap-2">
          <div :class="['step-badge', step >= 2 ? 'active' : '']">2</div>
          <span class="font-semibold">품목</span>
        </div>
        <i class="pi pi-arrow-right text-gray-400"></i>
        <div class="flex items-center gap-2">
          <div :class="['step-badge', step >= 3 ? 'active' : '']">3</div>
          <span class="font-semibold">수량 조정</span>
        </div>
      </div>
    </div>

    <!-- 단계 1: 로케이션 선택 -->
    <div v-if="step === 1" class="card">
      <h3 class="text-lg font-semibold mb-4">로케이션 스캔</h3>
      <div class="form-field mb-4">
        <label class="form-label required">로케이션 바코드</label>
        <BarcodeInput
          v-model="locationBarcode"
          :class="{ 'p-invalid': locationError }"
          placeholder="로케이션 스캔"
          autofocus
          @scan="handleLocationScan"
        />
        <small v-if="locationError" class="p-error">{{ locationError }}</small>
      </div>

      <div v-if="selectedLocation" class="p-4 bg-blue-50 rounded mt-4">
        <h4 class="font-semibold mb-2">선택된 로케이션</h4>
        <div class="grid grid-cols-2 gap-2 text-sm">
          <div>
            <span class="text-gray-600">로케이션 코드:</span>
            <span class="font-semibold ml-2">{{ selectedLocation.location_code }}</span>
          </div>
          <div>
            <span class="text-gray-600">구역:</span>
            <span class="font-semibold ml-2">{{ selectedLocation.zone }}</span>
          </div>
        </div>
        <Button
          label="다음 단계"
          icon="pi pi-arrow-right"
          class="mt-4"
          @click="goToStep2"
        />
      </div>
    </div>

    <!-- 단계 2: 품목 선택 -->
    <div v-if="step === 2" class="card">
      <div class="flex justify-between items-center mb-4">
        <h3 class="text-lg font-semibold">품목 스캔</h3>
        <Button
          label="이전"
          icon="pi pi-arrow-left"
          severity="secondary"
          size="small"
          @click="goToStep1"
        />
      </div>

      <div class="p-4 bg-gray-50 rounded mb-4">
        <span class="text-sm text-gray-600">로케이션:</span>
        <span class="font-semibold ml-2">{{ selectedLocation.location_code }}</span>
      </div>

      <div class="form-field mb-4">
        <label class="form-label required">품목 바코드</label>
        <BarcodeInput
          v-model="itemBarcode"
          :class="{ 'p-invalid': itemError }"
          placeholder="품목 스캔"
          autofocus
          @scan="handleItemScan"
        />
        <small v-if="itemError" class="p-error">{{ itemError }}</small>
      </div>

      <div v-if="selectedItem && currentInventory" class="p-4 bg-blue-50 rounded mt-4">
        <h4 class="font-semibold mb-2">선택된 품목</h4>
        <div class="grid grid-cols-2 gap-2 text-sm mb-4">
          <div>
            <span class="text-gray-600">품목명:</span>
            <span class="font-semibold ml-2">{{ selectedItem.name }}</span>
          </div>
          <div>
            <span class="text-gray-600">품목코드:</span>
            <span class="font-semibold ml-2">{{ selectedItem.item_code }}</span>
          </div>
          <div>
            <span class="text-gray-600">현재 재고:</span>
            <span class="font-semibold ml-2 text-blue-600">{{ currentInventory.quantity }} {{ selectedItem.unit }}</span>
          </div>
          <div>
            <span class="text-gray-600">할당 수량:</span>
            <span class="font-semibold ml-2">{{ currentInventory.allocated_quantity }} {{ selectedItem.unit }}</span>
          </div>
        </div>
        <Button
          label="다음 단계"
          icon="pi pi-arrow-right"
          @click="goToStep3"
        />
      </div>
    </div>

    <!-- 단계 3: 수량 조정 -->
    <div v-if="step === 3" class="card">
      <div class="flex justify-between items-center mb-4">
        <h3 class="text-lg font-semibold">재고 조정</h3>
        <Button
          label="이전"
          icon="pi pi-arrow-left"
          severity="secondary"
          size="small"
          @click="goToStep2"
        />
      </div>

      <div class="p-4 bg-gray-50 rounded mb-4">
        <div class="grid grid-cols-2 gap-2 text-sm">
          <div>
            <span class="text-gray-600">로케이션:</span>
            <span class="font-semibold ml-2">{{ selectedLocation.location_code }}</span>
          </div>
          <div>
            <span class="text-gray-600">품목:</span>
            <span class="font-semibold ml-2">{{ selectedItem.name }}</span>
          </div>
        </div>
      </div>

      <div class="grid grid-cols-3 gap-4 mb-6">
        <div class="p-4 bg-blue-50 rounded text-center">
          <div class="text-sm text-gray-600 mb-1">현재 재고</div>
          <div class="text-2xl font-bold text-blue-600">{{ currentInventory.quantity }}</div>
          <div class="text-sm text-gray-500">{{ selectedItem.unit }}</div>
        </div>
        <div class="p-4 bg-green-50 rounded text-center">
          <div class="text-sm text-gray-600 mb-1">실사 수량</div>
          <div class="text-2xl font-bold text-green-600">{{ adjustmentForm.adjusted_quantity }}</div>
          <div class="text-sm text-gray-500">{{ selectedItem.unit }}</div>
        </div>
        <div class="p-4 rounded text-center" :class="differenceClass">
          <div class="text-sm text-gray-600 mb-1">차이</div>
          <div class="text-2xl font-bold">{{ differenceDisplay }}</div>
          <div class="text-sm text-gray-500">{{ selectedItem.unit }}</div>
        </div>
      </div>

      <div class="form-field mb-4">
        <label class="form-label required">실사 수량</label>
        <InputNumber
          v-model="adjustmentForm.adjusted_quantity"
          :class="{ 'p-invalid': adjustmentErrors.adjusted_quantity }"
          :min="0"
          class="w-full"
          placeholder="실제 확인한 수량"
        />
        <small v-if="adjustmentErrors.adjusted_quantity" class="p-error">{{ adjustmentErrors.adjusted_quantity }}</small>
      </div>

      <div class="form-field mb-4">
        <label class="form-label required">조정 사유</label>
        <Dropdown
          v-model="adjustmentForm.reason_code"
          :options="reasonOptions"
          optionLabel="label"
          optionValue="value"
          :class="{ 'p-invalid': adjustmentErrors.reason_code }"
          placeholder="사유 선택"
          class="w-full"
        />
        <small v-if="adjustmentErrors.reason_code" class="p-error">{{ adjustmentErrors.reason_code }}</small>
      </div>

      <div class="form-field mb-4">
        <label class="form-label" :class="{ 'required': adjustmentForm.reason_code === 'other' }">상세 사유</label>
        <Textarea
          v-model="adjustmentForm.reason_detail"
          rows="3"
          class="w-full"
          :class="{ 'p-invalid': adjustmentErrors.reason_detail }"
          placeholder="조정 사유를 상세히 입력해주세요"
        />
        <small v-if="adjustmentErrors.reason_detail" class="p-error">{{ adjustmentErrors.reason_detail }}</small>
      </div>

      <div class="flex justify-end gap-2 pt-4 border-t">
        <Button
          label="취소"
          severity="secondary"
          @click="resetForm"
        />
        <Button
          label="조정 확정"
          severity="success"
          icon="pi pi-check"
          @click="handleAdjust"
          :loading="adjusting"
          :disabled="!canAdjust"
        />
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import BarcodeInput from '@/components/common/BarcodeInput.vue'
import InputNumber from 'primevue/inputnumber'
import Dropdown from 'primevue/dropdown'
import Textarea from 'primevue/textarea'
import Button from 'primevue/button'

const router = useRouter()
const toast = useToast()

const step = ref(1)
const locationBarcode = ref('')
const itemBarcode = ref('')
const locationError = ref('')
const itemError = ref('')

const selectedLocation = ref(null)
const selectedItem = ref(null)
const currentInventory = ref(null)
const adjusting = ref(false)

const adjustmentForm = ref({
  adjusted_quantity: 0,
  reason_code: null,
  reason_detail: ''
})

const adjustmentErrors = ref({})

const reasonOptions = [
  { label: '실사 차이', value: 'physical_count' },
  { label: '파손', value: 'damage' },
  { label: '분실', value: 'theft' },
  { label: '기한 만료', value: 'expiry' },
  { label: '시스템 오류', value: 'system_error' },
  { label: '기타', value: 'other' }
]

const difference = computed(() => {
  if (!currentInventory.value) return 0
  return adjustmentForm.value.adjusted_quantity - currentInventory.value.quantity
})

const differenceDisplay = computed(() => {
  const diff = difference.value
  return diff > 0 ? `+${diff}` : diff.toString()
})

const differenceClass = computed(() => {
  const diff = difference.value
  if (diff > 0) return 'bg-green-50'
  if (diff < 0) return 'bg-red-50'
  return 'bg-gray-50'
})

const canAdjust = computed(() => {
  return adjustmentForm.value.adjusted_quantity >= 0 &&
         adjustmentForm.value.reason_code !== null &&
         (adjustmentForm.value.reason_code !== 'other' || adjustmentForm.value.reason_detail.trim() !== '')
})

async function handleLocationScan() {
  locationError.value = ''

  try {
    const searchValue = locationBarcode.value.trim()
    console.log('[AdjustmentPage] Scanning location:', searchValue)

    const response = await api.get('/api/v1/locations', {
      params: {
        q: {
          barcode_or_location_code_eq: searchValue
        }
      }
    })

    if (response.data.data && response.data.data.length > 0) {
      selectedLocation.value = response.data.data[0]
      console.log('[AdjustmentPage] Found location:', selectedLocation.value)

      toast.add({
        severity: 'success',
        summary: '확인',
        detail: `로케이션: ${selectedLocation.value.location_code}`,
        life: 2000
      })
    } else {
      locationError.value = `로케이션을 찾을 수 없습니다. (입력값: ${searchValue})`
    }
  } catch (error) {
    console.error('Failed to scan location:', error)
    locationError.value = '로케이션 조회 실패'
  }
}

async function handleItemScan() {
  itemError.value = ''

  try {
    const searchValue = itemBarcode.value.trim()
    console.log('[AdjustmentPage] Scanning item:', searchValue)

    // 품목 조회
    const itemResponse = await api.get('/api/v1/items', {
      params: {
        q: {
          barcode_or_item_code_eq: searchValue
        }
      }
    })

    if (!itemResponse.data.data || itemResponse.data.data.length === 0) {
      itemError.value = `품목을 찾을 수 없습니다. (입력값: ${searchValue})`
      return
    }

    selectedItem.value = itemResponse.data.data[0]
    console.log('[AdjustmentPage] Found item:', selectedItem.value)

    // 해당 로케이션의 재고 조회
    const inventoryResponse = await api.get('/api/v1/inventories', {
      params: {
        q: {
          location_id_eq: selectedLocation.value.id,
          item_id_eq: selectedItem.value.id
        }
      }
    })

    if (!inventoryResponse.data.data || inventoryResponse.data.data.length === 0) {
      itemError.value = `해당 로케이션에 이 품목의 재고가 없습니다.`
      selectedItem.value = null
      return
    }

    currentInventory.value = inventoryResponse.data.data[0]
    adjustmentForm.value.adjusted_quantity = currentInventory.value.quantity

    toast.add({
      severity: 'success',
      summary: '확인',
      detail: `품목: ${selectedItem.value.name}`,
      life: 2000
    })
  } catch (error) {
    console.error('Failed to scan item:', error)
    itemError.value = '품목 조회 실패'
  }
}

async function handleAdjust() {
  adjustmentErrors.value = {}

  // Validation
  if (!adjustmentForm.value.reason_code) {
    adjustmentErrors.value.reason_code = '조정 사유를 선택하세요.'
    return
  }

  if (adjustmentForm.value.reason_code === 'other' && !adjustmentForm.value.reason_detail.trim()) {
    adjustmentErrors.value.reason_detail = '상세 사유를 입력하세요.'
    return
  }

  const adjustmentQuantity = adjustmentForm.value.adjusted_quantity - currentInventory.value.quantity

  adjusting.value = true

  try {
    const payload = {
      adjustment: {
        item_id: selectedItem.value.id,
        location_id: selectedLocation.value.id,
        lot_number: currentInventory.value.lot_number || null,
        adjustment_quantity: adjustmentQuantity,
        reason_code: adjustmentForm.value.reason_code,
        reason_detail: adjustmentForm.value.reason_detail || null
      }
    }

    const response = await api.post('/api/v1/adjustments', payload)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '재고 조정이 등록되었습니다.',
      life: 3000
    })

    // 폼 리셋
    resetForm()
  } catch (error) {
    console.error('Failed to adjust inventory:', error)

    const errorMessage = error.response?.data?.error || '재고 조정에 실패했습니다.'
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: errorMessage,
      life: 5000
    })
  } finally {
    adjusting.value = false
  }
}

function goToStep1() {
  step.value = 1
  selectedItem.value = null
  currentInventory.value = null
  itemBarcode.value = ''
  itemError.value = ''
}

function goToStep2() {
  step.value = 2
}

function goToStep3() {
  step.value = 3
}

function resetForm() {
  step.value = 1
  locationBarcode.value = ''
  itemBarcode.value = ''
  locationError.value = ''
  itemError.value = ''
  selectedLocation.value = null
  selectedItem.value = null
  currentInventory.value = null
  adjustmentForm.value = {
    adjusted_quantity: 0,
    reason_code: null,
    reason_detail: ''
  }
  adjustmentErrors.value = {}
}

function goToList() {
  router.push({ name: 'inventories' })
}
</script>

<style scoped>
.form-label.required::after {
  content: ' *';
  color: #ef4444;
}

.form-field {
  display: flex;
  flex-direction: column;
}

.form-label {
  font-weight: 600;
  margin-bottom: 0.5rem;
  color: #374151;
}

.step-badge {
  width: 32px;
  height: 32px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  background-color: #e5e7eb;
  color: #6b7280;
  font-weight: 600;
}

.step-badge.active {
  background-color: #3b82f6;
  color: white;
}
</style>
