<template>
  <div class="cycle-count-list">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">재고 실사 관리</h1>
      <Button
        label="실사 계획 생성"
        icon="pi pi-plus"
        @click="goToCreate"
      />
    </div>

    <SearchPanel @search="handleSearch" @reset="handleReset">
      <div class="form-field">
        <label class="form-label">실사 번호</label>
        <InputText v-model="filters.countNumber" placeholder="실사 번호" class="w-full" />
      </div>
      <div class="form-field">
        <label class="form-label">실사 일자</label>
        <Calendar v-model="filters.countDate" dateFormat="yy-mm-dd" class="w-full" />
      </div>
      <div class="form-field">
        <label class="form-label">로케이션</label>
        <InputText v-model="filters.locationCode" placeholder="로케이션 코드" class="w-full" />
      </div>
      <div class="form-field">
        <label class="form-label">상태</label>
        <Dropdown
          v-model="filters.status"
          :options="statusOptions"
          optionLabel="label"
          optionValue="value"
          placeholder="전체"
          class="w-full"
        />
      </div>
    </SearchPanel>

    <div class="card">
      <DataTableLazy
        :data="cycleCounts"
        :total-records="totalRecords"
        :loading="loading"
        :per-page="perPage"
        :current-page="currentPage"
        @page-change="handlePageChange"
      >
        <Column field="count_number" header="실사 번호" sortable style="width: 150px" />
        <Column field="count_date" header="실사 일자" sortable style="width: 120px">
          <template #body="{ data }">
            {{ formatDate(data.count_date) }}
          </template>
        </Column>
        <Column field="location" header="로케이션" style="width: 150px">
          <template #body="{ data }">
            {{ data.location?.location_code || '전체' }}
          </template>
        </Column>
        <Column field="status" header="상태" sortable style="width: 120px">
          <template #body="{ data }">
            <Tag :severity="getStatusSeverity(data.status)">
              {{ getStatusLabel(data.status) }}
            </Tag>
          </template>
        </Column>
        <Column field="counted_by" header="실사자" style="width: 120px">
          <template #body="{ data }">
            {{ data.counted_by?.name || '-' }}
          </template>
        </Column>
        <Column field="created_at" header="생성일" sortable style="width: 150px">
          <template #body="{ data }">
            {{ formatDateTime(data.created_at) }}
          </template>
        </Column>
        <Column header="작업" style="width: 250px">
          <template #body="{ data }">
            <div class="flex gap-2">
              <Button
                label="상세"
                size="small"
                severity="info"
                text
                @click="goToDetail(data.id)"
              />
              <Button
                v-if="data.status === 'scheduled'"
                label="시작"
                size="small"
                severity="success"
                @click="startCount(data)"
              />
              <Button
                v-if="data.status === 'in_progress'"
                label="실사 진행"
                size="small"
                severity="info"
                @click="goToExecute(data.id)"
              />
              <Button
                v-if="['scheduled', 'in_progress'].includes(data.status)"
                icon="pi pi-times"
                size="small"
                severity="danger"
                text
                @click="confirmCancel(data)"
              />
            </div>
          </template>
        </Column>
      </DataTableLazy>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useConfirm } from 'primevue/useconfirm'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import SearchPanel from '@/components/common/SearchPanel.vue'
import DataTableLazy from '@/components/common/DataTableLazy.vue'
import InputText from 'primevue/inputtext'
import Calendar from 'primevue/calendar'
import Dropdown from 'primevue/dropdown'
import Button from 'primevue/button'
import Column from 'primevue/column'
import Tag from 'primevue/tag'

const router = useRouter()
const confirm = useConfirm()
const toast = useToast()

const cycleCounts = ref([])
const loading = ref(false)
const totalRecords = ref(0)
const currentPage = ref(1)
const perPage = ref(20)

const filters = ref({
  countNumber: '',
  countDate: null,
  locationCode: '',
  status: null
})

const statusOptions = [
  { label: '전체', value: null },
  { label: '예정', value: 'scheduled' },
  { label: '진행중', value: 'in_progress' },
  { label: '완료', value: 'completed' },
  { label: '취소', value: 'cancelled' }
]

function getStatusLabel(status) {
  const labels = {
    scheduled: '예정',
    in_progress: '진행중',
    completed: '완료',
    cancelled: '취소'
  }
  return labels[status] || status
}

function getStatusSeverity(status) {
  const severities = {
    scheduled: 'warn',
    in_progress: 'info',
    completed: 'success',
    cancelled: 'danger'
  }
  return severities[status] || 'secondary'
}

function formatDate(date) {
  if (!date) return '-'
  return new Date(date).toLocaleDateString('ko-KR')
}

function formatDateTime(datetime) {
  if (!datetime) return '-'
  return new Date(datetime).toLocaleString('ko-KR')
}

async function fetchCycleCounts() {
  loading.value = true
  try {
    const params = {
      page: currentPage.value,
      per_page: perPage.value,
      q: {}
    }

    if (filters.value.countNumber) {
      params.q['count_number_cont'] = filters.value.countNumber
    }
    if (filters.value.countDate) {
      const dateStr = filters.value.countDate.toISOString().split('T')[0]
      params.q['count_date_eq'] = dateStr
    }
    if (filters.value.locationCode) {
      params.q['location_location_code_cont'] = filters.value.locationCode
    }
    if (filters.value.status) {
      params.q['status_eq'] = filters.value.status
    }

    const response = await api.get('/api/v1/cycle_counts', { params })
    cycleCounts.value = response.data.data
    totalRecords.value = response.data.meta?.total_count || 0
  } catch (error) {
    console.error('Failed to fetch cycle counts:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '실사 목록 조회에 실패했습니다.',
      life: 3000
    })
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  currentPage.value = 1
  fetchCycleCounts()
}

function handleReset() {
  filters.value = {
    countNumber: '',
    countDate: null,
    locationCode: '',
    status: null
  }
  currentPage.value = 1
  fetchCycleCounts()
}

function handlePageChange({ page, perPage: newPerPage }) {
  currentPage.value = page
  perPage.value = newPerPage
  fetchCycleCounts()
}

function goToCreate() {
  router.push({ name: 'cycle-count-create' })
}

function goToDetail(id) {
  router.push({ name: 'cycle-count-detail', params: { id } })
}

function goToExecute(id) {
  router.push({ name: 'cycle-count-execute', params: { id } })
}

async function startCount(cycleCount) {
  try {
    await api.post(`/api/v1/cycle_counts/${cycleCount.id}/start`)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '실사가 시작되었습니다.',
      life: 3000
    })

    fetchCycleCounts()
  } catch (error) {
    console.error('Failed to start cycle count:', error)

    const errorMessage = error.response?.data?.error || '실사 시작에 실패했습니다.'
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: errorMessage,
      life: 5000
    })
  }
}

function confirmCancel(cycleCount) {
  confirm.require({
    message: `${cycleCount.count_number} 실사를 취소하시겠습니까?`,
    header: '취소 확인',
    icon: 'pi pi-exclamation-triangle',
    acceptLabel: '취소',
    rejectLabel: '아니오',
    accept: () => cancelCount(cycleCount.id)
  })
}

async function cancelCount(id) {
  try {
    await api.post(`/api/v1/cycle_counts/${id}/cancel`)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '실사가 취소되었습니다.',
      life: 3000
    })

    fetchCycleCounts()
  } catch (error) {
    console.error('Failed to cancel cycle count:', error)

    const errorMessage = error.response?.data?.error || '실사 취소에 실패했습니다.'
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: errorMessage,
      life: 5000
    })
  }
}

onMounted(() => {
  fetchCycleCounts()
})
</script>
