<template>
  <div class="transfer-execute">
    <div class="flex items-center gap-4 mb-6">
      <Button icon="pi pi-arrow-left" severity="secondary" text @click="goBack" />
      <h1 class="text-2xl font-bold text-gray-800">재고 이동 완료</h1>
    </div>

    <div v-if="!transfer" class="card">
      <div class="text-center py-8">
        <i class="pi pi-spin pi-spinner text-4xl text-gray-400"></i>
        <p class="text-gray-600 mt-4">이동 정보를 불러오는 중...</p>
      </div>
    </div>

    <template v-else>
      <!-- 이동 정보 -->
      <div class="card mb-4">
        <div class="flex justify-between items-start mb-4">
          <div>
            <h2 class="text-xl font-semibold">{{ transfer.transfer_number }}</h2>
            <Tag :severity="getStatusSeverity(transfer.status)" class="mt-2">
              {{ getStatusLabel(transfer.status) }}
            </Tag>
          </div>
          <div class="text-right text-sm text-gray-600">
            <div>등록: {{ formatDateTime(transfer.created_at) }}</div>
            <div v-if="transfer.status === 'in_progress' || transfer.status === 'completed'">
              업데이트: {{ formatDateTime(transfer.updated_at) }}
            </div>
          </div>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-4 mb-4">
          <!-- 품목 정보 -->
          <div class="p-4 border rounded">
            <div class="text-sm text-gray-500 mb-2">품목</div>
            <div class="font-semibold">{{ transfer.item?.code }}</div>
            <div class="text-sm text-gray-600">{{ transfer.item?.name }}</div>
            <div class="text-sm text-gray-500 mt-2">LOT: {{ transfer.lot_number || '-' }}</div>
          </div>

          <!-- 수량 -->
          <div class="p-4 border rounded">
            <div class="text-sm text-gray-500 mb-2">이동 수량</div>
            <div class="text-2xl font-bold text-blue-600">
              {{ transfer.quantity?.toLocaleString() }}
            </div>
          </div>

          <!-- 출발 로케이션 -->
          <div class="p-4 border rounded">
            <div class="text-sm text-gray-500 mb-2">출발 로케이션</div>
            <div class="font-semibold">{{ transfer.from_location?.location_code }}</div>
          </div>

          <!-- 도착 로케이션 -->
          <div class="p-4 border rounded" :class="{ 'bg-green-50 border-green-300': locationConfirmed }">
            <div class="text-sm text-gray-500 mb-2">도착 로케이션</div>
            <div class="font-semibold">{{ transfer.to_location?.location_code }}</div>
            <div v-if="locationConfirmed" class="text-green-600 text-sm mt-2">
              <i class="pi pi-check-circle"></i> 확인됨
            </div>
          </div>
        </div>

        <!-- 사유 -->
        <div v-if="transfer.reason" class="p-4 bg-gray-50 rounded">
          <div class="text-sm text-gray-500 mb-1">사유</div>
          <div class="text-gray-700">{{ transfer.reason }}</div>
        </div>
      </div>

      <!-- 로케이션 확인 -->
      <div v-if="transfer.status === 'in_progress'" class="card">
        <h3 class="text-lg font-semibold mb-4">도착 로케이션 확인</h3>

        <div class="mb-4 p-4 bg-blue-50 rounded-lg">
          <div class="flex items-center gap-2 text-sm text-blue-800">
            <i class="pi pi-info-circle"></i>
            <span>도착 로케이션 바코드를 스캔하여 이동을 완료하세요</span>
          </div>
        </div>

        <div class="form-field">
          <label class="form-label">로케이션 바코드</label>
          <BarcodeInput
            v-model="locationCode"
            placeholder="도착 로케이션을 스캔하세요"
            @scan="handleLocationScan"
            :disabled="locationConfirmed"
          />
        </div>

        <div v-if="locationConfirmed" class="mt-6 flex gap-2">
          <Button
            label="취소"
            severity="secondary"
            @click="goBack"
            class="flex-1"
          />
          <Button
            label="이동 완료"
            icon="pi pi-check"
            severity="success"
            @click="completeTransfer"
            :loading="completing"
            class="flex-1"
          />
        </div>
      </div>

      <!-- 완료된 이동 -->
      <div v-else-if="transfer.status === 'completed'" class="card">
        <div class="text-center py-8">
          <i class="pi pi-check-circle text-6xl text-green-500"></i>
          <h3 class="text-xl font-semibold mt-4 text-gray-800">이동이 완료되었습니다</h3>
          <p class="text-gray-600 mt-2">
            완료: {{ formatDateTime(transfer.completed_at) }}
          </p>
          <p class="text-gray-600">
            완료자: {{ transfer.completed_by?.name }}
          </p>
          <Button
            label="목록으로"
            icon="pi pi-list"
            class="mt-6"
            @click="goBack"
          />
        </div>
      </div>

      <!-- 취소된 이동 -->
      <div v-else-if="transfer.status === 'cancelled'" class="card">
        <div class="text-center py-8">
          <i class="pi pi-times-circle text-6xl text-red-500"></i>
          <h3 class="text-xl font-semibold mt-4 text-gray-800">취소된 이동입니다</h3>
          <Button
            label="목록으로"
            icon="pi pi-list"
            class="mt-6"
            @click="goBack"
          />
        </div>
      </div>

      <!-- 대기중 이동 -->
      <div v-else class="card">
        <div class="text-center py-8">
          <i class="pi pi-clock text-6xl text-yellow-500"></i>
          <h3 class="text-xl font-semibold mt-4 text-gray-800">이동이 시작되지 않았습니다</h3>
          <p class="text-gray-600 mt-2">목록에서 '시작' 버튼을 눌러 이동을 시작하세요</p>
          <Button
            label="목록으로"
            icon="pi pi-list"
            class="mt-6"
            @click="goBack"
          />
        </div>
      </div>
    </template>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import BarcodeInput from '@/components/common/BarcodeInput.vue'
import Button from 'primevue/button'
import Tag from 'primevue/tag'

const route = useRoute()
const router = useRouter()
const toast = useToast()

const transfer = ref(null)
const locationCode = ref('')
const locationConfirmed = ref(false)
const completing = ref(false)

function getStatusLabel(status) {
  const labels = {
    pending: '대기',
    in_progress: '진행중',
    completed: '완료',
    cancelled: '취소'
  }
  return labels[status] || status
}

function getStatusSeverity(status) {
  const severities = {
    pending: 'warn',
    in_progress: 'info',
    completed: 'success',
    cancelled: 'danger'
  }
  return severities[status] || 'secondary'
}

function formatDateTime(datetime) {
  if (!datetime) return '-'
  return new Date(datetime).toLocaleString('ko-KR')
}

async function fetchTransfer() {
  try {
    const response = await api.get(`/api/v1/transfers/${route.params.id}`)
    transfer.value = response.data.data
  } catch (error) {
    console.error('Failed to fetch transfer:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '이동 정보를 불러올 수 없습니다.',
      life: 3000
    })
    goBack()
  }
}

async function handleLocationScan() {
  if (!locationCode.value || !transfer.value) return

  try {
    const response = await api.get('/api/v1/locations', {
      params: {
        q: {
          barcode_or_location_code_eq: locationCode.value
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

    const location = locations[0]

    console.log('Location scan debug:', {
      scanned_location_id: location.id,
      scanned_location_id_type: typeof location.id,
      expected_location_id: transfer.value.to_location_id,
      expected_location_id_type: typeof transfer.value.to_location_id,
      scanned_location_code: location.location_code,
      expected_location_code: transfer.value.to_location?.location_code
    })

    // 도착 로케이션 확인
    if (Number(location.id) !== Number(transfer.value.to_location_id)) {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: `잘못된 로케이션입니다.\n예상 ID: ${transfer.value.to_location_id} (${transfer.value.to_location?.location_code})\n스캔 ID: ${location.id} (${location.location_code})`,
        life: 5000
      })
      return
    }

    locationConfirmed.value = true
    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '로케이션이 확인되었습니다.',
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

async function completeTransfer() {
  if (!locationConfirmed.value) {
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '도착 로케이션을 먼저 확인하세요.',
      life: 3000
    })
    return
  }

  completing.value = true

  try {
    await api.post(`/api/v1/transfers/${transfer.value.id}/complete`)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '재고 이동이 완료되었습니다.',
      life: 3000
    })

    // 상태 새로고침
    await fetchTransfer()
  } catch (error) {
    console.error('Failed to complete transfer:', error)

    const errorMessage = error.response?.data?.error || '재고 이동 완료에 실패했습니다.'
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: errorMessage,
      life: 5000
    })
  } finally {
    completing.value = false
  }
}

function goBack() {
  router.push({ name: 'transfers' })
}

onMounted(() => {
  fetchTransfer()
})
</script>
