<template>
  <div class="inbound-detail">
    <div class="flex items-center gap-4 mb-6">
      <Button icon="pi pi-arrow-left" severity="secondary" text @click="goBack" />
      <h1 class="text-2xl font-bold text-gray-800">입고 상세</h1>
      <div class="ml-auto flex items-center gap-2">
        <Button
          v-if="inbound && canStartReceiving"
          label="검수 시작"
          icon="pi pi-check-circle"
          @click="goToReceiving"
        />
        <Button
          v-if="inbound && canStartPutaway"
          label="적치"
          icon="pi pi-box"
          @click="goToPutaway"
        />
        <Button
          v-if="inbound && canComplete"
          label="입고 확정"
          icon="pi pi-check"
          severity="success"
          @click="handleComplete"
          :loading="completing"
        />
        <Tag v-if="inbound" :severity="getStatusSeverity(inbound.status)">
          {{ getStatusLabel(inbound.status) }}
        </Tag>
      </div>
    </div>

    <div v-if="loading" class="text-center py-8">
      <i class="pi pi-spin pi-spinner text-2xl"></i>
    </div>

    <template v-else-if="inbound">
      <div class="card mb-6">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">입고 정보</h2>
        <div class="grid grid-cols-2 md:grid-cols-4 gap-4">
          <div class="info-item">
            <span class="info-label">입고번호</span>
            <span class="info-value">{{ inbound.inbound_number }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">거래처</span>
            <span class="info-value">{{ inbound.partner?.name }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">예정일</span>
            <span class="info-value">{{ inbound.expected_date }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">입고일</span>
            <span class="info-value">{{ inbound.received_date || '-' }}</span>
          </div>
        </div>
      </div>

      <div class="card">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">입고 품목</h2>
        <DataTable :value="inbound.lines" responsiveLayout="scroll">
          <Column field="line_number" header="순번" />
          <Column field="item.item_code" header="품목코드" />
          <Column field="item.name" header="품목명" />
          <Column field="expected_quantity" header="예정수량" />
          <Column field="received_quantity" header="입고수량" />
          <Column field="defect_quantity" header="불량수량" />
          <Column field="location.location_code" header="적재위치" />
          <Column field="status" header="상태">
            <template #body="{ data }">
              <Tag :severity="getLineStatusSeverity(data.status)">
                {{ getLineStatusLabel(data.status) }}
              </Tag>
            </template>
          </Column>
        </DataTable>
      </div>
    </template>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import Button from 'primevue/button'
import Tag from 'primevue/tag'
import DataTable from 'primevue/datatable'
import Column from 'primevue/column'

const route = useRoute()
const router = useRouter()
const toast = useToast()

const inbound = ref(null)
const loading = ref(false)
const completing = ref(false)

// 검수 시작 가능 여부 (예정 또는 도착 상태)
const canStartReceiving = computed(() => {
  if (!inbound.value) return false
  return ['scheduled', 'arrived'].includes(inbound.value.status)
})

// 적치 시작 가능 여부 (검수중이고 putaway 상태의 라인이 있을 때)
const canStartPutaway = computed(() => {
  if (!inbound.value) return false
  if (inbound.value.status !== 'receiving') return false
  return inbound.value.lines?.some(line => line.status === 'putaway')
})

// 입고 확정 가능 여부 (검수중이고 모든 라인이 completed일 때)
const canComplete = computed(() => {
  if (!inbound.value) return false
  if (inbound.value.status !== 'receiving') return false
  if (!inbound.value.lines || inbound.value.lines.length === 0) return false
  return inbound.value.lines.every(line => line.status === 'completed')
})

const statusLabels = {
  scheduled: '예정',
  arrived: '도착',
  receiving: '진행중',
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

function getStatusLabel(status) {
  return statusLabels[status] || status
}

function getStatusSeverity(status) {
  const severities = {
    scheduled: 'info',
    arrived: 'warn',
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

async function fetchInbound() {
  loading.value = true
  try {
    const response = await api.get(`/api/v1/inbounds/${route.params.id}`)
    inbound.value = response.data.data
  } catch (error) {
    console.error('Failed to fetch inbound:', error)
  } finally {
    loading.value = false
  }
}

function goBack() {
  router.push('/inbounds')
}

function goToReceiving() {
  router.push({ name: 'inbound-receiving', params: { id: route.params.id } })
}

function goToPutaway() {
  router.push({ name: 'inbound-putaway', params: { id: route.params.id } })
}

async function handleComplete() {
  completing.value = true

  try {
    await api.post(`/api/v1/inbounds/${route.params.id}/complete`)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '입고가 확정되었습니다.',
      life: 3000
    })

    // 입고 정보 새로고침
    await fetchInbound()
  } catch (error) {
    console.error('Failed to complete inbound:', error)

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
        detail: '입고 확정에 실패했습니다.',
        life: 3000
      })
    }
  } finally {
    completing.value = false
  }
}

onMounted(() => {
  fetchInbound()
})
</script>

<style scoped>
.info-item {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
}

.info-label {
  font-size: 0.875rem;
  color: #6b7280;
}

.info-value {
  font-weight: 500;
  color: #1f2937;
}
</style>
