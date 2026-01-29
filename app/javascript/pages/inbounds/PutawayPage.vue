<template>
  <div class="putaway-page">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">입고 적치</h1>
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

      <!-- 적치 리스트 -->
      <div class="card mb-4">
        <h3 class="text-lg font-semibold mb-4">적치 리스트</h3>
        <DataTable :value="putawayLines" class="mb-4">
          <Column field="line_number" header="라인" style="width: 80px" />
          <Column field="item.item_code" header="품목코드" />
          <Column field="item.name" header="품목명" />
          <Column field="lot_number" header="LOT번호" />
          <Column field="received_quantity" header="입고수량" />
          <Column field="location.location_code" header="적재위치">
            <template #body="{ data }">
              <span v-if="data.location" class="font-semibold text-green-600">
                {{ data.location.location_code }}
              </span>
              <span v-else class="text-gray-400">-</span>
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
                v-if="data.status === 'putaway'"
                label="적치"
                size="small"
                @click="startPutaway(data)"
              />
            </template>
          </Column>
        </DataTable>
      </div>

      <!-- 적치 다이얼로그 -->
      <Dialog
        v-model:visible="putawayDialog"
        modal
        :closable="false"
        :style="{ width: '600px' }"
      >
        <template #header>
          <h3 class="text-xl font-bold">로케이션 적치</h3>
        </template>

        <div v-if="currentLine">
          <div class="mb-4 p-4 bg-blue-50 rounded">
            <div class="grid grid-cols-2 gap-2 text-sm">
              <div>
                <span class="text-gray-600">품목:</span>
                <span class="font-semibold ml-2">{{ currentLine.item?.name }}</span>
              </div>
              <div>
                <span class="text-gray-600">품목코드:</span>
                <span class="font-mono font-semibold ml-2">{{ currentLine.item?.item_code }}</span>
              </div>
              <div>
                <span class="text-gray-600">LOT번호:</span>
                <span class="font-mono font-semibold ml-2">{{ currentLine.lot_number }}</span>
              </div>
              <div>
                <span class="text-gray-600">입고수량:</span>
                <span class="font-semibold ml-2 text-blue-600">{{ currentLine.received_quantity }}</span>
              </div>
            </div>
          </div>

          <div class="form-field mb-4">
            <label class="form-label required">로케이션 바코드</label>
            <BarcodeInput
              v-model="putawayForm.location_barcode"
              :class="{ 'p-invalid': putawayErrors.location }"
              placeholder="로케이션 스캔"
              autofocus
              @scan="handleLocationScan"
            />
            <small v-if="putawayErrors.location" class="p-error">{{ putawayErrors.location }}</small>
          </div>

          <div class="form-field mb-4">
            <label class="form-label required">적치 수량</label>
            <InputNumber
              v-model="putawayForm.quantity"
              :class="{ 'p-invalid': putawayErrors.quantity }"
              :disabled="!putawayForm.location_id"
              :min="1"
              :max="currentLine.received_quantity"
              class="w-full"
            />
            <small v-if="putawayErrors.quantity" class="p-error">{{ putawayErrors.quantity }}</small>
          </div>
        </div>

        <template #footer>
          <Button
            label="취소"
            severity="secondary"
            @click="cancelPutaway"
          />
          <Button
            label="확인"
            @click="confirmPutaway"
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
const putawayDialog = ref(false)
const currentLine = ref(null)
const submitting = ref(false)

const putawayForm = ref({
  location_barcode: '',
  location_id: null,
  quantity: 1
})

const putawayErrors = ref({})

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

// 적치 대기 중인 라인만 필터링
const putawayLines = computed(() => {
  if (!inbound.value?.lines) return []
  return inbound.value.lines.filter(line =>
    line.status === 'putaway' || line.status === 'completed'
  )
})

const progressPercentage = computed(() => {
  if (!inbound.value?.lines) return 0
  const lines = inbound.value.lines
  const totalLines = lines.length
  const completedLines = lines.filter(line => line.status === 'completed').length
  return totalLines > 0 ? Math.round((completedLines / totalLines) * 100) : 0
})

const canConfirm = computed(() => {
  return putawayForm.value.location_id &&
         putawayForm.value.quantity > 0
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

function startPutaway(line) {
  currentLine.value = line
  putawayForm.value = {
    location_barcode: '',
    location_id: null,
    quantity: line.received_quantity
  }
  putawayErrors.value = {}
  putawayDialog.value = true
}

function cancelPutaway() {
  putawayDialog.value = false
  currentLine.value = null
  putawayForm.value = {
    location_barcode: '',
    location_id: null,
    quantity: 1
  }
  putawayErrors.value = {}
}

async function handleLocationScan() {
  putawayErrors.value.location = null

  try {
    const searchValue = putawayForm.value.location_barcode.trim()
    console.log('[PutawayPage] Scanning location:', searchValue)

    // 바코드 또는 로케이션 코드로 조회
    const response = await api.get('/api/v1/locations', {
      params: {
        q: {
          barcode_or_location_code_eq: searchValue
        }
      }
    })

    console.log('[PutawayPage] Location API response:', response.data)

    if (response.data.data && response.data.data.length > 0) {
      const location = response.data.data[0]
      console.log('[PutawayPage] Found location:', location)

      putawayForm.value.location_id = location.id
      console.log('Location set, location_id:', putawayForm.value.location_id)

      toast.add({
        severity: 'success',
        summary: '확인',
        detail: `로케이션: ${location.location_code}`,
        life: 2000
      })
    } else {
      console.log('No location found')
      putawayErrors.value.location = `로케이션을 찾을 수 없습니다. (입력값: ${searchValue})`
      putawayForm.value.location_id = null
    }
  } catch (error) {
    console.error('Failed to scan location:', error)
    putawayErrors.value.location = '로케이션 조회 실패'
  }
}

async function confirmPutaway() {
  putawayErrors.value = {}
  submitting.value = true

  try {
    const payload = {
      lines: [{
        id: currentLine.value.id,
        location_id: putawayForm.value.location_id,
        quantity: putawayForm.value.quantity,
        lot_number: currentLine.value.lot_number
      }]
    }

    console.log('[PutawayPage] Putaway payload:', payload)
    await api.post(`/api/v1/inbounds/${inboundId.value}/putaway`, payload)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '적치가 완료되었습니다.',
      life: 3000
    })

    // 입고 정보 새로고침
    await fetchInbound()
    cancelPutaway()
  } catch (error) {
    console.error('Failed to putaway:', error)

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
        detail: '적치 처리에 실패했습니다.',
        life: 3000
      })
    }
  } finally {
    submitting.value = false
  }
}

async function fetchInbound() {
  try {
    console.log('[PutawayPage] Fetching inbound:', inboundId.value)
    const response = await api.get(`/api/v1/inbounds/${inboundId.value}`)
    console.log('[PutawayPage] Inbound API response:', response.data)
    inbound.value = response.data.data
    console.log('[PutawayPage] Updated inbound.value:', inbound.value)
    console.log('[PutawayPage] Current status:', inbound.value.status)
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
