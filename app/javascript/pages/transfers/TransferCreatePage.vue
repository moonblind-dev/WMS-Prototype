<template>
  <div class="transfer-create">
    <div class="flex items-center gap-4 mb-6">
      <Button icon="pi pi-arrow-left" severity="secondary" text @click="goBack" />
      <h1 class="text-2xl font-bold text-gray-800">재고 이동 등록</h1>
    </div>

    <div class="card">
      <form @submit.prevent="handleSubmit">
        <!-- Step Indicator -->
        <div class="mb-6 p-4 bg-blue-50 rounded-lg">
          <div class="flex items-center gap-2 text-sm">
            <i class="pi pi-info-circle text-blue-600"></i>
            <span class="text-blue-800">
              {{ currentStep === 1 ? '출발 로케이션 스캔' :
                 currentStep === 2 ? '품목 스캔' :
                 currentStep === 3 ? '도착 로케이션 스캔' : '수량 입력' }}
            </span>
          </div>
        </div>

        <!-- Step 1: 출발 로케이션 -->
        <div v-if="currentStep === 1" class="space-y-4">
          <h3 class="text-lg font-semibold">출발 로케이션</h3>
          <div class="form-field">
            <label class="form-label">로케이션 바코드</label>
            <BarcodeInput
              v-model="fromLocationCode"
              placeholder="로케이션을 스캔하세요"
              @scan="handleFromLocationScan"
            />
          </div>
          <div v-if="fromLocation" class="p-4 bg-green-50 border border-green-200 rounded">
            <div class="font-semibold text-green-800">{{ fromLocation.location_code }}</div>
          </div>
          <Button
            v-if="fromLocation"
            label="다음"
            icon="pi pi-arrow-right"
            @click="currentStep = 2"
            class="w-full"
          />
        </div>

        <!-- Step 2: 품목 선택 -->
        <div v-if="currentStep === 2" class="space-y-4">
          <h3 class="text-lg font-semibold">품목 선택</h3>
          <div class="form-field">
            <label class="form-label">품목 바코드</label>
            <BarcodeInput
              v-model="itemCode"
              placeholder="품목을 스캔하세요"
              @scan="handleItemScan"
            />
          </div>

          <div v-if="availableInventories.length > 0" class="space-y-2">
            <label class="form-label">재고 선택</label>
            <div
              v-for="inv in availableInventories"
              :key="`${inv.item_id}-${inv.lot_number}`"
              class="p-3 border rounded cursor-pointer hover:bg-gray-50"
              :class="{ 'border-blue-500 bg-blue-50': selectedInventory?.id === inv.id }"
              @click="selectInventory(inv)"
            >
              <div class="flex justify-between items-start">
                <div>
                  <div class="font-semibold">{{ inv.item?.code }} - {{ inv.item?.name }}</div>
                  <div class="text-sm text-gray-600">LOT: {{ inv.lot_number || '-' }}</div>
                </div>
                <div class="text-right">
                  <div class="font-semibold text-green-600">
                    가용: {{ inv.quantity - inv.allocated_quantity }}
                  </div>
                  <div class="text-sm text-gray-500">
                    전체: {{ inv.quantity }}
                  </div>
                </div>
              </div>
            </div>
          </div>

          <div class="flex gap-2">
            <Button
              label="이전"
              icon="pi pi-arrow-left"
              severity="secondary"
              @click="currentStep = 1"
              class="flex-1"
            />
            <Button
              v-if="selectedInventory"
              label="다음"
              icon="pi pi-arrow-right"
              @click="currentStep = 3"
              class="flex-1"
            />
          </div>
        </div>

        <!-- Step 3: 도착 로케이션 -->
        <div v-if="currentStep === 3" class="space-y-4">
          <h3 class="text-lg font-semibold">도착 로케이션</h3>
          <div class="form-field">
            <label class="form-label">로케이션 바코드</label>
            <BarcodeInput
              v-model="toLocationCode"
              placeholder="로케이션을 스캔하세요"
              @scan="handleToLocationScan"
            />
          </div>
          <div v-if="toLocation" class="p-4 bg-green-50 border border-green-200 rounded">
            <div class="font-semibold text-green-800">{{ toLocation.location_code }}</div>
          </div>
          <div class="flex gap-2">
            <Button
              label="이전"
              icon="pi pi-arrow-left"
              severity="secondary"
              @click="currentStep = 2"
              class="flex-1"
            />
            <Button
              v-if="toLocation"
              label="다음"
              icon="pi pi-arrow-right"
              @click="currentStep = 4"
              class="flex-1"
            />
          </div>
        </div>

        <!-- Step 4: 수량 입력 및 확인 -->
        <div v-if="currentStep === 4" class="space-y-4">
          <h3 class="text-lg font-semibold">이동 정보 확인</h3>

          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div class="p-4 border rounded">
              <div class="text-sm text-gray-500 mb-1">출발 로케이션</div>
              <div class="font-semibold">{{ fromLocation?.location_code }}</div>
            </div>

            <div class="p-4 border rounded">
              <div class="text-sm text-gray-500 mb-1">도착 로케이션</div>
              <div class="font-semibold">{{ toLocation?.location_code }}</div>
            </div>

            <div class="p-4 border rounded md:col-span-2">
              <div class="text-sm text-gray-500 mb-1">품목</div>
              <div class="font-semibold">{{ selectedInventory?.item?.code }} - {{ selectedInventory?.item?.name }}</div>
              <div class="text-sm text-gray-600">LOT: {{ selectedInventory?.lot_number || '-' }}</div>
              <div class="text-sm text-green-600 mt-1">
                가용 수량: {{ selectedInventory ? selectedInventory.quantity - selectedInventory.allocated_quantity : 0 }}
              </div>
            </div>
          </div>

          <div class="form-field">
            <label class="form-label required">이동 수량</label>
            <InputNumber
              v-model="form.quantity"
              :min="1"
              :max="selectedInventory ? selectedInventory.quantity - selectedInventory.allocated_quantity : 1"
              showButtons
              class="w-full"
              :class="{ 'p-invalid': errors.quantity }"
            />
            <small v-if="errors.quantity" class="p-error">{{ errors.quantity }}</small>
          </div>

          <div class="form-field">
            <label class="form-label">사유</label>
            <Textarea
              v-model="form.reason"
              rows="3"
              class="w-full"
              placeholder="이동 사유를 입력하세요 (선택사항)"
            />
          </div>

          <div class="flex gap-2 pt-4 border-t">
            <Button
              label="이전"
              icon="pi pi-arrow-left"
              severity="secondary"
              @click="currentStep = 3"
              class="flex-1"
            />
            <Button
              label="등록"
              icon="pi pi-check"
              type="submit"
              :loading="submitting"
              class="flex-1"
            />
          </div>
        </div>
      </form>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import BarcodeInput from '@/components/common/BarcodeInput.vue'
import Button from 'primevue/button'
import InputNumber from 'primevue/inputnumber'
import Textarea from 'primevue/textarea'

const router = useRouter()
const toast = useToast()

const currentStep = ref(1)
const fromLocationCode = ref('')
const fromLocation = ref(null)
const itemCode = ref('')
const availableInventories = ref([])
const selectedInventory = ref(null)
const toLocationCode = ref('')
const toLocation = ref(null)

const form = ref({
  quantity: 1,
  reason: ''
})

const errors = ref({})
const submitting = ref(false)

async function handleFromLocationScan() {
  if (!fromLocationCode.value) return

  try {
    const response = await api.get('/api/v1/locations', {
      params: {
        q: {
          barcode_or_location_code_eq: fromLocationCode.value
        }
      }
    })

    const locations = response.data.data
    if (locations.length === 0) {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: '로케이션을 찾을 수 없습니다.',
        life: 3000
      })
      return
    }

    fromLocation.value = locations[0]

    // 해당 로케이션의 재고 조회
    const invResponse = await api.get('/api/v1/inventories', {
      params: {
        q: {
          location_id_eq: fromLocation.value.id
        }
      }
    })

    if (invResponse.data.data.length === 0) {
      toast.add({
        severity: 'warn',
        summary: '알림',
        detail: '해당 로케이션에 재고가 없습니다.',
        life: 3000
      })
      fromLocation.value = null
      return
    }

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: `로케이션: ${fromLocation.value.location_code}`,
      life: 2000
    })
  } catch (error) {
    console.error('Failed to fetch location:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '로케이션 조회에 실패했습니다.',
      life: 3000
    })
  }
}

async function handleItemScan() {
  if (!itemCode.value || !fromLocation.value) return

  try {
    // 품목 조회
    const itemResponse = await api.get('/api/v1/items', {
      params: {
        q: {
          barcode_or_item_code_eq: itemCode.value
        }
      }
    })

    const items = itemResponse.data.data
    if (items.length === 0) {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: '품목을 찾을 수 없습니다.',
        life: 3000
      })
      return
    }

    const item = items[0]

    // 해당 로케이션에서 해당 품목의 재고 조회
    const invResponse = await api.get('/api/v1/inventories', {
      params: {
        q: {
          location_id_eq: fromLocation.value.id,
          item_id_eq: item.id
        }
      }
    })

    const inventories = invResponse.data.data.filter(inv => {
      const available = inv.quantity - inv.allocated_quantity
      return available > 0
    })

    if (inventories.length === 0) {
      toast.add({
        severity: 'warn',
        summary: '알림',
        detail: '해당 로케이션에 가용 재고가 없습니다.',
        life: 3000
      })
      return
    }

    availableInventories.value = inventories

    // 하나만 있으면 자동 선택
    if (inventories.length === 1) {
      selectInventory(inventories[0])
    }

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: `${inventories.length}개의 재고를 찾았습니다.`,
      life: 2000
    })
  } catch (error) {
    console.error('Failed to fetch item:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '품목 조회에 실패했습니다.',
      life: 3000
    })
  }
}

function selectInventory(inventory) {
  selectedInventory.value = inventory
  form.value.quantity = Math.min(1, inventory.quantity - inventory.allocated_quantity)
}

async function handleToLocationScan() {
  if (!toLocationCode.value) return

  try {
    const response = await api.get('/api/v1/locations', {
      params: {
        q: {
          barcode_or_location_code_eq: toLocationCode.value
        }
      }
    })

    const locations = response.data.data
    if (locations.length === 0) {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: '로케이션을 찾을 수 없습니다.',
        life: 3000
      })
      return
    }

    toLocation.value = locations[0]

    if (toLocation.value.id === fromLocation.value.id) {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: '출발 로케이션과 도착 로케이션이 같습니다.',
        life: 3000
      })
      toLocation.value = null
      return
    }

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: `로케이션: ${toLocation.value.location_code}`,
      life: 2000
    })
  } catch (error) {
    console.error('Failed to fetch location:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '로케이션 조회에 실패했습니다.',
      life: 3000
    })
  }
}

async function handleSubmit() {
  errors.value = {}

  if (!fromLocation.value || !selectedInventory.value || !toLocation.value) {
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '모든 정보를 입력해주세요.',
      life: 3000
    })
    return
  }

  if (!form.value.quantity || form.value.quantity <= 0) {
    errors.value.quantity = '수량을 입력하세요.'
    return
  }

  const maxQuantity = selectedInventory.value.quantity - selectedInventory.value.allocated_quantity
  if (form.value.quantity > maxQuantity) {
    errors.value.quantity = `가용 수량을 초과했습니다. (최대: ${maxQuantity})`
    return
  }

  submitting.value = true

  try {
    const payload = {
      transfer: {
        item_id: selectedInventory.value.item_id || selectedInventory.value.item?.id,
        from_location_id: fromLocation.value.id,
        to_location_id: toLocation.value.id,
        quantity: form.value.quantity,
        lot_number: selectedInventory.value.lot_number || null,
        reason: form.value.reason || null
      }
    }

    console.log('Transfer payload:', payload)

    await api.post('/api/v1/transfers', payload)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '재고 이동이 등록되었습니다.',
      life: 3000
    })

    router.push({ name: 'transfers' })
  } catch (error) {
    console.error('Failed to create transfer:', error)

    if (error.response?.data?.errors) {
      const serverErrors = error.response.data.errors
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: serverErrors[0] || '재고 이동 등록에 실패했습니다.',
        life: 5000
      })
    } else {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: '재고 이동 등록에 실패했습니다.',
        life: 3000
      })
    }
  } finally {
    submitting.value = false
  }
}

function goBack() {
  router.push({ name: 'transfers' })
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
</style>
