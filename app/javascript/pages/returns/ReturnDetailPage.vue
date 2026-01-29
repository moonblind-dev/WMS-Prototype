<template>
  <div class="return-detail-page">
    <div class="page-header">
      <h1>반품 상세</h1>
      <div class="header-actions">
        <Button v-if="returnData.status === 'registered'" label="입고" icon="pi pi-download" @click="goToReceive" />
        <Button v-if="returnData.status === 'received'" label="검수" icon="pi pi-eye" @click="goToInspect" />
        <Button v-if="returnData.status === 'inspected'" label="완료" icon="pi pi-check" class="p-button-success" @click="completeReturn" />
        <Button v-if="['registered', 'received'].includes(returnData.status)" label="취소" icon="pi pi-times" class="p-button-danger" @click="cancelReturn" />
        <Button label="목록" icon="pi pi-list" class="p-button-secondary" @click="goToList" />
      </div>
    </div>

    <Card class="info-card">
      <template #title>기본 정보</template>
      <template #content>
        <div class="info-grid">
          <div class="info-item">
            <label>반품번호</label>
            <span>{{ returnData.return_number }}</span>
          </div>
          <div class="info-item">
            <label>거래처</label>
            <span>{{ returnData.partner_name }}</span>
          </div>
          <div class="info-item">
            <label>반품일자</label>
            <span>{{ returnData.return_date }}</span>
          </div>
          <div class="info-item">
            <label>상태</label>
            <Tag :value="getStatusLabel(returnData.status)" :severity="getStatusSeverity(returnData.status)" />
          </div>
          <div class="info-item">
            <label>원출고번호</label>
            <span>{{ returnData.original_outbound_number || '-' }}</span>
          </div>
          <div class="info-item">
            <label>반품사유</label>
            <span>{{ returnData.return_reason || '-' }}</span>
          </div>
          <div class="info-item">
            <label>입고일시</label>
            <span>{{ formatDateTime(returnData.received_at) }}</span>
          </div>
          <div class="info-item">
            <label>입고자</label>
            <span>{{ returnData.received_by_name || '-' }}</span>
          </div>
          <div class="info-item">
            <label>검수일시</label>
            <span>{{ formatDateTime(returnData.inspected_at) }}</span>
          </div>
          <div class="info-item">
            <label>검수자</label>
            <span>{{ returnData.inspected_by_name || '-' }}</span>
          </div>
          <div class="info-item">
            <label>완료일시</label>
            <span>{{ formatDateTime(returnData.completed_at) }}</span>
          </div>
          <div class="info-item full-width">
            <label>비고</label>
            <span>{{ returnData.notes || '-' }}</span>
          </div>
        </div>
      </template>
    </Card>

    <Card class="summary-card">
      <template #title>반품 요약</template>
      <template #content>
        <div class="summary-grid">
          <div class="summary-item">
            <label>총 품목 수</label>
            <span class="value">{{ returnData.total_lines }}</span>
          </div>
          <div class="summary-item">
            <label>예상 수량</label>
            <span class="value">{{ returnData.total_expected_quantity }}</span>
          </div>
          <div class="summary-item">
            <label>입고 수량</label>
            <span class="value">{{ returnData.total_received_quantity }}</span>
          </div>
          <div class="summary-item">
            <label>재입고 품목</label>
            <span class="value success">{{ restockCount }}</span>
          </div>
          <div class="summary-item">
            <label>폐기 품목</label>
            <span class="value danger">{{ scrapCount }}</span>
          </div>
          <div class="summary-item">
            <label>공급사 반송</label>
            <span class="value warning">{{ returnToVendorCount }}</span>
          </div>
        </div>
      </template>
    </Card>

    <Card class="lines-card">
      <template #title>반품 품목</template>
      <template #content>
        <DataTable :value="returnLines" stripedRows>
          <Column field="item_code" header="품목코드" />
          <Column field="item_name" header="품목명" />
          <Column field="lot_number" header="LOT번호">
            <template #body="{ data }">
              {{ data.lot_number || '-' }}
            </template>
          </Column>
          <Column field="expected_quantity" header="예상수량" />
          <Column field="received_quantity" header="입고수량">
            <template #body="{ data }">
              <span :class="getQuantityClass(data)">
                {{ data.received_quantity || 0 }}
              </span>
            </template>
          </Column>
          <Column field="difference" header="차이">
            <template #body="{ data }">
              <span :class="getDifferenceClass(data.difference)">
                {{ formatDifference(data.difference) }}
              </span>
            </template>
          </Column>
          <Column field="condition" header="상태">
            <template #body="{ data }">
              <Tag v-if="data.condition !== 'pending'" :value="getConditionLabel(data.condition)" :severity="getConditionSeverity(data.condition)" />
              <span v-else>-</span>
            </template>
          </Column>
          <Column field="disposition" header="처리방법">
            <template #body="{ data }">
              <Tag v-if="data.disposition" :value="getDispositionLabel(data.disposition)" :severity="getDispositionSeverity(data.disposition)" />
              <span v-else>-</span>
            </template>
          </Column>
          <Column field="notes" header="메모">
            <template #body="{ data }">
              {{ data.notes || '-' }}
            </template>
          </Column>
        </DataTable>
      </template>
    </Card>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import axios from 'axios'
import Card from 'primevue/card'
import Button from 'primevue/button'
import DataTable from 'primevue/datatable'
import Column from 'primevue/column'
import Tag from 'primevue/tag'

const router = useRouter()
const route = useRoute()
const toast = useToast()

const returnData = ref({})
const returnLines = ref([])

const statusOptions = [
  { label: '등록', value: 'registered' },
  { label: '입고완료', value: 'received' },
  { label: '검수완료', value: 'inspected' },
  { label: '완료', value: 'completed' },
  { label: '취소', value: 'cancelled' }
]

const restockCount = computed(() => returnLines.value.filter(line => line.disposition === 'restock').length)
const scrapCount = computed(() => returnLines.value.filter(line => line.disposition === 'scrap').length)
const returnToVendorCount = computed(() => returnLines.value.filter(line => line.disposition === 'return_to_vendor').length)

const loadReturn = async () => {
  try {
    const response = await axios.get(`/api/v1/returns/${route.params.id}`)
    returnData.value = response.data.data
    returnLines.value = response.data.data.return_lines || []
  } catch (error) {
    console.error('Error loading return:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '반품 정보를 불러오는데 실패했습니다.',
      life: 3000
    })
  }
}

const completeReturn = async () => {
  if (!confirm(`반품 ${returnData.value.return_number}를 완료하시겠습니까?`)) return

  try {
    await axios.post(`/api/v1/returns/${route.params.id}/complete`)
    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '반품이 완료되었습니다.',
      life: 3000
    })
    loadReturn()
  } catch (error) {
    console.error('Error completing return:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '반품 완료에 실패했습니다.',
      life: 3000
    })
  }
}

const cancelReturn = async () => {
  if (!confirm(`반품 ${returnData.value.return_number}를 취소하시겠습니까?`)) return

  try {
    await axios.post(`/api/v1/returns/${route.params.id}/cancel`)
    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '반품이 취소되었습니다.',
      life: 3000
    })
    loadReturn()
  } catch (error) {
    console.error('Error cancelling return:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '반품 취소에 실패했습니다.',
      life: 3000
    })
  }
}

const formatDateTime = (datetime) => {
  if (!datetime) return '-'
  return new Date(datetime).toLocaleString('ko-KR')
}

const formatDifference = (diff) => {
  if (diff === undefined || diff === null) return '-'
  return diff > 0 ? `+${diff}` : diff.toString()
}

const getQuantityClass = (data) => {
  if (!data.received_quantity) return ''
  return data.received_quantity === data.expected_quantity ? 'text-success' : 'text-warning'
}

const getDifferenceClass = (diff) => {
  if (diff === undefined || diff === null || diff === 0) return ''
  return diff > 0 ? 'text-info' : 'text-danger'
}

const getStatusLabel = (status) => {
  const option = statusOptions.find(opt => opt.value === status)
  return option ? option.label : status
}

const getStatusSeverity = (status) => {
  const severityMap = {
    registered: 'info',
    received: 'warning',
    inspected: 'success',
    completed: 'success',
    cancelled: 'danger'
  }
  return severityMap[status] || 'info'
}

const getConditionLabel = (condition) => {
  const labels = {
    good: '양호',
    damaged: '파손',
    defective: '불량',
    pending: '대기'
  }
  return labels[condition] || condition
}

const getConditionSeverity = (condition) => {
  const severities = {
    good: 'success',
    damaged: 'warning',
    defective: 'danger',
    pending: 'info'
  }
  return severities[condition] || 'info'
}

const getDispositionLabel = (disposition) => {
  const labels = {
    restock: '재입고',
    scrap: '폐기',
    return_to_vendor: '공급사 반송'
  }
  return labels[disposition] || disposition
}

const getDispositionSeverity = (disposition) => {
  const severities = {
    restock: 'success',
    scrap: 'danger',
    return_to_vendor: 'warning'
  }
  return severities[disposition] || 'info'
}

const goToList = () => {
  console.log('goToList clicked')
  try {
    router.push({ name: 'returns' })
    console.log('Navigation to returns initiated')
  } catch (error) {
    console.error('Error navigating to returns:', error)
  }
}

const goToReceive = () => {
  router.push({ name: 'return-receive', params: { id: route.params.id } })
}

const goToInspect = () => {
  router.push({ name: 'return-inspect', params: { id: route.params.id } })
}

onMounted(() => {
  loadReturn()
})
</script>

<style scoped>
.return-detail-page {
  padding: 1.5rem;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 1.5rem;
}

.page-header h1 {
  margin: 0;
  font-size: 1.75rem;
  font-weight: 600;
}

.header-actions {
  display: flex;
  gap: 0.5rem;
}

.info-card,
.summary-card,
.lines-card {
  margin-bottom: 1.5rem;
}

.info-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 1.5rem;
}

.info-item {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
}

.info-item.full-width {
  grid-column: 1 / -1;
}

.info-item label {
  font-size: 0.75rem;
  color: #94a3b8;
  font-weight: 500;
}

.info-item span {
  font-size: 1rem;
  color: #1e293b;
  font-weight: 500;
}

.summary-grid {
  display: grid;
  grid-template-columns: repeat(6, 1fr);
  gap: 1.5rem;
}

.summary-item {
  text-align: center;
  padding: 1rem;
  background: #f8fafc;
  border-radius: 8px;
}

.summary-item label {
  display: block;
  font-size: 0.75rem;
  color: #64748b;
  margin-bottom: 0.5rem;
}

.summary-item .value {
  display: block;
  font-size: 1.5rem;
  font-weight: 600;
  color: #1e293b;
}

.summary-item .value.success {
  color: #10b981;
}

.summary-item .value.danger {
  color: #ef4444;
}

.summary-item .value.warning {
  color: #f59e0b;
}

.text-success {
  color: #10b981;
  font-weight: 600;
}

.text-warning {
  color: #f59e0b;
  font-weight: 600;
}

.text-info {
  color: #3b82f6;
  font-weight: 600;
}

.text-danger {
  color: #ef4444;
  font-weight: 600;
}
</style>
