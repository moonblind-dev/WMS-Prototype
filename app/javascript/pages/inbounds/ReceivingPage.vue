<template>
  <div class="receiving-page">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">입고 검수</h1>
      <Button
        label="목록으로"
        icon="pi pi-list"
        severity="secondary"
        @click="goToList"
      />
    </div>

    <div v-if="!inbound" class="card">
      <div class="text-center py-8">
        <i class="pi pi-spin pi-spinner text-4xl text-gray-400"></i>
        <p class="text-gray-500 mt-4">입고 정보를 불러오는 중...</p>
      </div>
    </div>

    <div v-else>
      <!-- 입고 정보 -->
      <div class="card mb-4">
        <div class="grid grid-cols-2 gap-4">
          <div>
            <label class="text-sm text-gray-600">입고번호</label>
            <p class="font-semibold text-lg">{{ inbound.inbound_number }}</p>
          </div>
          <div>
            <label class="text-sm text-gray-600">공급업체</label>
            <p class="font-semibold">{{ inbound.partner?.name }}</p>
          </div>
          <div>
            <label class="text-sm text-gray-600">상태</label>
            <Tag :severity="getStatusSeverity(inbound.status)">
              {{ getStatusLabel(inbound.status) }}
            </Tag>
          </div>
          <div>
            <label class="text-sm text-gray-600">진행률</label>
            <ProgressBar :value="progressPercentage" />
          </div>
        </div>
      </div>

      <!-- 검수 리스트 -->
      <div class="card mb-4">
        <h3 class="text-lg font-semibold mb-4">검수 리스트</h3>
        <DataTable :value="inbound.lines" class="mb-4">
          <Column field="line_number" header="라인" style="width: 80px" />
          <Column field="item.item_code" header="품목코드" />
          <Column field="item.name" header="품목명" />
          <Column field="lot_number" header="LOT번호" />
          <Column field="expected_quantity" header="예정수량" />
          <Column field="received_quantity" header="검수수량">
            <template #body="{ data }">
              <span :class="{ 'text-green-600 font-semibold': data.received_quantity >= data.expected_quantity }">
                {{ data.received_quantity || 0 }}
              </span>
            </template>
          </Column>
          <Column header="상태" style="width: 100px">
            <template #body="{ data }">
              <Tag :severity="getLineStatusSeverity(data.status)">
                {{ getLineStatusLabel(data.status) }}
              </Tag>
            </template>
          </Column>
          <Column header="액션" style="width: 100px">
            <template #body="{ data }">
              <Button
                v-if="data.received_quantity < data.expected_quantity"
                label="검수"
                size="small"
                @click="startReceiving(data)"
              />
            </template>
          </Column>
        </DataTable>
      </div>

      <!-- 검수 다이얼로그 -->
      <Dialog
        v-model:visible="receivingDialog"
        modal
        :closable="false"
        :style="{ width: '600px' }"
      >
        <template #header>
          <h3 class="text-xl font-bold">입고 검수</h3>
        </template>

        <div v-if="currentLine">
          <div class="mb-4 p-4 bg-blue-50 rounded">
            <div class="grid grid-cols-2 gap-2 text-sm">
              <div>
                <span class="text-gray-600">품목:</span>
                <span class="font-semibold ml-2">{{ currentLine.item?.name }}</span>
              </div>
              <div>
                <span class="text-gray-600">LOT번호:</span>
                <span class="font-mono font-semibold ml-2">{{ currentLine.lot_number }}</span>
              </div>
              <div>
                <span class="text-gray-600">예정수량:</span>
                <span class="font-semibold ml-2">{{ currentLine.expected_quantity }}</span>
              </div>
              <div>
                <span class="text-gray-600">남은수량:</span>
                <span class="font-semibold ml-2 text-blue-600">
                  {{ currentLine.expected_quantity - (currentLine.received_quantity || 0) }}
                </span>
              </div>
            </div>
          </div>

          <div class="form-field mb-4">
            <label class="form-label required">품목 바코드</label>
            <BarcodeInput
              v-model="receiveForm.item_barcode"
              :class="{ 'p-invalid': receiveErrors.item }"
              placeholder="품목 스캔"
              autofocus
              @scan="handleItemScan"
            />
            <small v-if="receiveErrors.item" class="p-error">{{ receiveErrors.item }}</small>
          </div>

          <div class="form-field mb-4">
            <label class="form-label required">검수 수량</label>
            <InputNumber
              v-model="receiveForm.quantity"
              :class="{ 'p-invalid': receiveErrors.quantity }"
              :disabled="!receiveForm.item_id"
              :min="1"
              :max="currentLine.expected_quantity - (currentLine.received_quantity || 0)"
              class="w-full"
            />
            <small v-if="receiveErrors.quantity" class="p-error">{{ receiveErrors.quantity }}</small>
          </div>

          <div class="form-field mb-4">
            <label class="form-label">불량 수량</label>
            <InputNumber
              v-model="receiveForm.defect_quantity"
              :disabled="!receiveForm.item_id"
              :min="0"
              class="w-full"
            />
          </div>
        </div>

        <template #footer>
          <Button
            label="취소"
            severity="secondary"
            @click="cancelReceiving"
          />
          <Button
            label="확인"
            @click="confirmReceiving"
            :loading="submitting"
            :disabled="!canConfirm"
          />
        </template>
      </Dialog>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import BarcodeInput from '@/components/common/BarcodeInput.vue'
import DataTable from 'primevue/datatable'
import Column from 'primevue/column'
import Button from 'primevue/button'
import Tag from 'primevue/tag'
import ProgressBar from 'primevue/progressbar'
import Dialog from 'primevue/dialog'
import InputNumber from 'primevue/inputnumber'

const router = useRouter()
const route = useRoute()
const toast = useToast()

const inboundId = computed(() => route.params.id)
const inbound = ref(null)
const receivingDialog = ref(false)
const currentLine = ref(null)
const submitting = ref(false)

const receiveForm = ref({
  item_barcode: '',
  item_id: null,
  quantity: 1,
  defect_quantity: 0
})

const receiveErrors = ref({})

const statusLabels = {
  scheduled: '예정',
  arrived: '도착',
  receiving: '검수중',
  completed: '완료',
  cancelled: '취소'
}

const lineStatusLabels = {
  pending: '대기',
  receiving: '입고중',
  putaway: '적재대기',
  completed: '완료',
  cancelled: '취소'
}

const progressPercentage = computed(() => {
  if (!inbound.value?.lines) return 0
  const lines = inbound.value.lines
  const totalExpected = lines.reduce((sum, line) => sum + line.expected_quantity, 0)
  const totalReceived = lines.reduce((sum, line) => sum + (line.received_quantity || 0), 0)
  return totalExpected > 0 ? Math.round((totalReceived / totalExpected) * 100) : 0
})

const canConfirm = computed(() => {
  return receiveForm.value.item_id &&
         receiveForm.value.quantity > 0
})

function getStatusLabel(status) {
  return statusLabels[status] || status
}

function getStatusSeverity(status) {
  const severities = {
    scheduled: 'secondary',
    arrived: 'info',
    receiving: 'warn',
    completed: 'success',
    cancelled: 'danger'
  }
  return severities[status] || 'secondary'
}

function getLineStatusLabel(status) {
  return lineStatusLabels[status] || status
}

function getLineStatusSeverity(status) {
  const severities = {
    pending: 'secondary',
    receiving: 'warn',
    putaway: 'info',
    completed: 'success',
    cancelled: 'danger'
  }
  return severities[status] || 'secondary'
}

function startReceiving(line) {
  currentLine.value = line
  receiveForm.value = {
    item_barcode: '',
    item_id: null,
    quantity: line.expected_quantity - (line.received_quantity || 0),
    defect_quantity: 0
  }
  receiveErrors.value = {}
  receivingDialog.value = true
}

function cancelReceiving() {
  receivingDialog.value = false
  currentLine.value = null
  receiveForm.value = {
    item_barcode: '',
    item_id: null,
    quantity: 1,
    defect_quantity: 0
  }
  receiveErrors.value = {}
}

async function handleItemScan() {
  receiveErrors.value.item = null

  try {
    const searchValue = receiveForm.value.item_barcode.trim()
    console.log('[ReceivingPage] Scanning item:', searchValue)
    console.log('[ReceivingPage] Current line item_id:', currentLine.value.item_id, 'type:', typeof currentLine.value.item_id)

    // 바코드 또는 품목 코드로 조회
    const response = await api.get('/api/v1/items', {
      params: {
        q: {
          barcode_or_item_code_eq: searchValue
        }
      }
    })

    console.log('[ReceivingPage] Item API response:', response.data)
    console.log('[ReceivingPage] Expected item_id:', currentLine.value.item_id)

    if (response.data.data && response.data.data.length > 0) {
      const item = response.data.data[0]
      console.log('[ReceivingPage] Found item:', item)
      console.log('[ReceivingPage] Item ID:', item.id, 'type:', typeof item.id)
      console.log('[ReceivingPage] Expected ID:', currentLine.value.item_id, 'type:', typeof currentLine.value.item_id)
      console.log('[ReceivingPage] Comparison result:', Number(item.id), '===', Number(currentLine.value.item_id), '=', Number(item.id) === Number(currentLine.value.item_id))

      // 현재 라인의 품목과 일치하는지 확인 (타입 변환 후 비교)
      if (Number(item.id) === Number(currentLine.value.item_id)) {
        receiveForm.value.item_id = item.id
        console.log('Item matched, set item_id:', receiveForm.value.item_id)
        toast.add({
          severity: 'success',
          summary: '확인',
          detail: `품목: ${item.name}`,
          life: 2000
        })
      } else {
        console.log('Item mismatch:', item.id, 'vs', currentLine.value.item_id)
        receiveErrors.value.item = `품목이 일치하지 않습니다. (입력: ${item.name}, 예상: ${currentLine.value.item?.name})`
        receiveForm.value.item_id = null
      }
    } else {
      console.log('No item found')
      receiveErrors.value.item = `품목을 찾을 수 없습니다. (입력값: ${searchValue})`
      receiveForm.value.item_id = null
    }
  } catch (error) {
    console.error('Failed to scan item:', error)
    receiveErrors.value.item = '품목 조회 실패'
  }
}

async function confirmReceiving() {
  receiveErrors.value = {}
  submitting.value = true

  try {
    const payload = {
      lines: [{
        id: currentLine.value.id,
        received_quantity: (currentLine.value.received_quantity || 0) + receiveForm.value.quantity,
        defect_quantity: (currentLine.value.defect_quantity || 0) + receiveForm.value.defect_quantity
      }]
    }

    await api.post(`/api/v1/inbounds/${inboundId.value}/receive`, payload)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '검수가 완료되었습니다.',
      life: 3000
    })

    // 입고 정보 새로고침
    await fetchInbound()
    cancelReceiving()
  } catch (error) {
    console.error('Failed to receive:', error)

    if (error.response?.data?.error) {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: error.response.data.error,
        life: 5000
      })
    } else {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: '검수 처리에 실패했습니다.',
        life: 3000
      })
    }
  } finally {
    submitting.value = false
  }
}

async function fetchInbound() {
  try {
    console.log('[ReceivingPage] Fetching inbound:', inboundId.value)
    const response = await api.get(`/api/v1/inbounds/${inboundId.value}`)
    console.log('[ReceivingPage] Inbound API response:', response.data)
    inbound.value = response.data.data
    console.log('[ReceivingPage] Updated inbound.value:', inbound.value)
    console.log('[ReceivingPage] Current status:', inbound.value.status)
  } catch (error) {
    console.error('Failed to fetch inbound:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '입고 정보를 불러올 수 없습니다.',
      life: 3000
    })
  }
}

function goToList() {
  router.push({ name: 'inbounds' })
}

onMounted(() => {
  fetchInbound()
})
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
