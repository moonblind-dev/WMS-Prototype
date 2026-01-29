<template>
  <div class="outbound-detail">
    <div class="flex items-center gap-4 mb-6">
      <Button icon="pi pi-arrow-left" severity="secondary" text @click="goBack" />
      <h1 class="text-2xl font-bold text-gray-800">출고 상세</h1>
      <div class="ml-auto flex items-center gap-2">
        <Button
          v-if="outbound && canAllocate"
          label="재고 할당"
          icon="pi pi-check-circle"
          @click="handleAllocate"
          :loading="allocating"
        />
        <Button
          v-if="outbound && canStartPicking"
          label="피킹 시작"
          icon="pi pi-shopping-cart"
          @click="goToPicking"
        />
        <Button
          v-if="outbound && canStartPacking"
          label="포장 시작"
          icon="pi pi-box"
          @click="goToPacking"
        />
        <Tag v-if="outbound" :severity="getStatusSeverity(outbound.status)">
          {{ getStatusLabel(outbound.status) }}
        </Tag>
      </div>
    </div>

    <div v-if="loading" class="text-center py-8">
      <i class="pi pi-spin pi-spinner text-2xl"></i>
    </div>

    <template v-else-if="outbound">
      <div class="card mb-6">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">출고 정보</h2>
        <div class="grid grid-cols-2 md:grid-cols-4 gap-4">
          <div class="info-item">
            <span class="info-label">출고번호</span>
            <span class="info-value">{{ outbound.outbound_number }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">고객</span>
            <span class="info-value">{{ outbound.partner?.name }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">출고예정일</span>
            <span class="info-value">{{ outbound.expected_date }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">출하일</span>
            <span class="info-value">{{ outbound.shipped_date || '-' }}</span>
          </div>
        </div>
      </div>

      <div class="card">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">출고 품목</h2>
        <DataTable :value="outbound.outbound_lines" responsiveLayout="scroll">
          <Column field="line_number" header="순번" />
          <Column field="item.item_code" header="품목코드" />
          <Column field="item.name" header="품목명" />
          <Column field="ordered_quantity" header="주문수량" />
          <Column field="allocated_quantity" header="할당수량" />
          <Column field="picked_quantity" header="피킹수량" />
          <Column field="location.location_code" header="피킹위치" />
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

const outbound = ref(null)
const loading = ref(false)
const allocating = ref(false)

const canAllocate = computed(() => {
  if (!outbound.value) return false
  return outbound.value.status === 'received'
})

const canStartPicking = computed(() => {
  if (!outbound.value) return false
  return ['allocated', 'picking'].includes(outbound.value.status)
})

const canStartPacking = computed(() => {
  if (!outbound.value) return false
  return ['picked', 'packing'].includes(outbound.value.status)
})

const statusLabels = {
  received: '접수',
  allocated: '할당',
  picking: '피킹중',
  picked: '피킹완료',
  packing: '포장중',
  packed: '포장완료',
  shipped: '출하',
  cancelled: '취소'
}

const lineStatusLabels = {
  pending: '대기',
  allocated: '할당',
  picking: '피킹중',
  picked: '피킹완료',
  short: '부족',
  cancelled: '취소'
}

function getStatusLabel(status) {
  return statusLabels[status] || status
}

function getStatusSeverity(status) {
  const severities = {
    received: 'info',
    allocated: 'info',
    picking: 'warn',
    picked: 'warn',
    packing: 'warn',
    packed: 'success',
    shipped: 'success',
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
    allocated: 'info',
    picking: 'warn',
    picked: 'success',
    short: 'danger',
    cancelled: 'danger'
  }
  return severities[status] || 'secondary'
}

async function fetchOutbound() {
  loading.value = true
  try {
    const response = await api.get(`/api/v1/outbounds/${route.params.id}`)
    outbound.value = response.data.data
  } catch (error) {
    console.error('Failed to fetch outbound:', error)
  } finally {
    loading.value = false
  }
}

async function handleAllocate() {
  allocating.value = true

  try {
    await api.post(`/api/v1/outbounds/${route.params.id}/allocate`)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '재고 할당이 완료되었습니다.',
      life: 3000
    })

    // 출고 정보 새로고침
    await fetchOutbound()
  } catch (error) {
    console.error('Failed to allocate:', error)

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
        detail: '재고 할당에 실패했습니다.',
        life: 3000
      })
    }
  } finally {
    allocating.value = false
  }
}

function goBack() {
  router.push('/outbounds')
}

function goToPicking() {
  router.push({ name: 'outbound-picking', params: { id: route.params.id } })
}

function goToPacking() {
  router.push({ name: 'outbound-packing', params: { id: route.params.id } })
}

onMounted(() => {
  fetchOutbound()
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
