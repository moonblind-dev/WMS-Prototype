<template>
  <div class="return-list-page">
    <div class="page-header">
      <h1>반품 관리</h1>
      <Button label="반품 등록" icon="pi pi-plus" @click="goToCreate" />
    </div>

    <Card class="filter-card">
      <template #content>
        <div class="filter-grid">
          <div class="filter-item">
            <label>반품번호</label>
            <InputText v-model="filters.return_number" placeholder="반품번호 검색" />
          </div>
          <div class="filter-item">
            <label>거래처</label>
            <InputText v-model="filters.partner_name" placeholder="거래처명 검색" />
          </div>
          <div class="filter-item">
            <label>반품일자</label>
            <Calendar v-model="filters.return_date" dateFormat="yy-mm-dd" showButtonBar />
          </div>
          <div class="filter-item">
            <label>상태</label>
            <Dropdown v-model="filters.status" :options="statusOptions" optionLabel="label" optionValue="value" placeholder="전체" showClear />
          </div>
        </div>
        <div class="filter-actions">
          <Button label="검색" icon="pi pi-search" @click="loadReturns" />
          <Button label="초기화" icon="pi pi-refresh" class="p-button-secondary" @click="resetFilters" />
        </div>
      </template>
    </Card>

    <Card class="data-card">
      <template #content>
        <DataTable :value="returns" :loading="loading" stripedRows>
          <Column field="return_number" header="반품번호" sortable>
            <template #body="{ data }">
              <a @click="goToDetail(data.id)" class="link">{{ data.return_number }}</a>
            </template>
          </Column>
          <Column field="partner_name" header="거래처" sortable />
          <Column field="return_date" header="반품일자" sortable />
          <Column field="status" header="상태" sortable>
            <template #body="{ data }">
              <Tag :value="getStatusLabel(data.status)" :severity="getStatusSeverity(data.status)" />
            </template>
          </Column>
          <Column field="return_reason" header="반품사유" />
          <Column field="total_expected_quantity" header="예상수량" />
          <Column field="total_received_quantity" header="입고수량" />
          <Column header="작업">
            <template #body="{ data }">
              <div class="action-buttons">
                <Button v-if="data.status === 'registered'" label="입고" icon="pi pi-download" size="small" @click="goToReceive(data.id)" />
                <Button v-if="data.status === 'received'" label="검수" icon="pi pi-eye" size="small" @click="goToInspect(data.id)" />
                <Button v-if="data.status === 'inspected'" label="완료" icon="pi pi-check" size="small" class="p-button-success" @click="completeReturn(data)" />
                <Button v-if="['registered', 'received'].includes(data.status)" label="취소" icon="pi pi-times" size="small" class="p-button-danger" @click="cancelReturn(data)" />
              </div>
            </template>
          </Column>
        </DataTable>

        <Paginator
          v-model:first="paginationFirst"
          :rows="paginationRows"
          :totalRecords="totalRecords"
          :rowsPerPageOptions="[10, 20, 50]"
          @page="onPageChange"
        />
      </template>
    </Card>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import axios from 'axios'
import Card from 'primevue/card'
import Button from 'primevue/button'
import InputText from 'primevue/inputtext'
import Calendar from 'primevue/calendar'
import Dropdown from 'primevue/dropdown'
import DataTable from 'primevue/datatable'
import Column from 'primevue/column'
import Tag from 'primevue/tag'
import Paginator from 'primevue/paginator'

const router = useRouter()
const toast = useToast()

const returns = ref([])
const loading = ref(false)
const filters = ref({
  return_number: '',
  partner_name: '',
  return_date: null,
  status: null
})

const statusOptions = [
  { label: '등록', value: 'registered' },
  { label: '입고완료', value: 'received' },
  { label: '검수완료', value: 'inspected' },
  { label: '완료', value: 'completed' },
  { label: '취소', value: 'cancelled' }
]

const paginationFirst = ref(0)
const paginationRows = ref(20)
const totalRecords = ref(0)

const currentPage = computed(() => Math.floor(paginationFirst.value / paginationRows.value) + 1)

const loadReturns = async () => {
  loading.value = true
  try {
    const params = {
      page: currentPage.value,
      per_page: paginationRows.value,
      q: {}
    }

    if (filters.value.return_number) {
      params.q.return_number_cont = filters.value.return_number
    }
    if (filters.value.partner_name) {
      params.q.partner_name_cont = filters.value.partner_name
    }
    if (filters.value.return_date) {
      params.q.return_date_eq = filters.value.return_date.toISOString().split('T')[0]
    }
    if (filters.value.status) {
      params.q.status_eq = filters.value.status
    }

    console.log('Fetching returns with params:', params)
    const response = await axios.get('/api/v1/returns', { params })
    console.log('Returns response:', response.data)
    returns.value = response.data.data
    totalRecords.value = response.data.meta.total_count
    console.log('Returns loaded:', returns.value.length)
  } catch (error) {
    console.error('Error loading returns:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '반품 목록을 불러오는데 실패했습니다.',
      life: 3000
    })
  } finally {
    loading.value = false
  }
}

const resetFilters = () => {
  filters.value = {
    return_number: '',
    partner_name: '',
    return_date: null,
    status: null
  }
  paginationFirst.value = 0
  loadReturns()
}

const onPageChange = (event) => {
  paginationFirst.value = event.first
  paginationRows.value = event.rows
  loadReturns()
}

const completeReturn = async (returnData) => {
  if (!confirm(`반품 ${returnData.return_number}를 완료하시겠습니까?`)) return

  try {
    await axios.post(`/api/v1/returns/${returnData.id}/complete`)
    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '반품이 완료되었습니다.',
      life: 3000
    })
    loadReturns()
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

const cancelReturn = async (returnData) => {
  if (!confirm(`반품 ${returnData.return_number}를 취소하시겠습니까?`)) return

  try {
    await axios.post(`/api/v1/returns/${returnData.id}/cancel`)
    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '반품이 취소되었습니다.',
      life: 3000
    })
    loadReturns()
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

const goToCreate = () => {
  router.push({ name: 'return-create' })
}

const goToDetail = (id) => {
  router.push({ name: 'return-detail', params: { id } })
}

const goToReceive = (id) => {
  router.push({ name: 'return-receive', params: { id } })
}

const goToInspect = (id) => {
  router.push({ name: 'return-inspect', params: { id } })
}

onMounted(() => {
  loadReturns()
})
</script>

<style scoped>
.return-list-page {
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

.filter-card {
  margin-bottom: 1.5rem;
}

.filter-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 1rem;
  margin-bottom: 1rem;
}

.filter-item {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.filter-item label {
  font-size: 0.875rem;
  font-weight: 500;
  color: #475569;
}

.filter-actions {
  display: flex;
  gap: 0.5rem;
  justify-content: flex-end;
}

.data-card {
  margin-bottom: 1rem;
}

.link {
  color: #1e40af;
  cursor: pointer;
  text-decoration: none;
}

.link:hover {
  text-decoration: underline;
}

.action-buttons {
  display: flex;
  gap: 0.5rem;
}
</style>
