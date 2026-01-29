<template>
  <div class="inbound-list">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">입고 관리</h1>
      <Button label="신규 입고" icon="pi pi-plus" @click="openCreateDialog" />
    </div>

    <SearchPanel @search="handleSearch" @reset="handleReset">
      <div class="form-field">
        <label class="form-label">입고번호</label>
        <InputText v-model="filters.inbound_number" placeholder="입고번호" class="w-full" />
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
        :data="inbounds"
        :total-records="totalRecords"
        :loading="loading"
        :per-page="perPage"
        :current-page="currentPage"
        @page-change="handlePageChange"
      >
        <Column field="inbound_number" header="입고번호" sortable>
          <template #body="{ data }">
            <router-link :to="`/inbounds/${data.id}`" class="text-blue-600 hover:underline">
              {{ data.inbound_number }}
            </router-link>
          </template>
        </Column>
        <Column field="partner.name" header="거래처" sortable />
        <Column field="expected_date" header="예정일" sortable />
        <Column field="received_date" header="입고일" sortable />
        <Column field="total_quantity" header="예정수량" />
        <Column field="received_quantity" header="입고수량" />
        <Column field="status" header="상태">
          <template #body="{ data }">
            <Tag :severity="getStatusSeverity(data.status)">
              {{ getStatusLabel(data.status) }}
            </Tag>
          </template>
        </Column>
      </DataTableLazy>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import api from '@/services/api'
import SearchPanel from '@/components/common/SearchPanel.vue'
import DataTableLazy from '@/components/common/DataTableLazy.vue'
import InputText from 'primevue/inputtext'
import Dropdown from 'primevue/dropdown'
import Button from 'primevue/button'
import Column from 'primevue/column'
import Tag from 'primevue/tag'

const router = useRouter()

const inbounds = ref([])
const loading = ref(false)
const totalRecords = ref(0)
const currentPage = ref(1)
const perPage = ref(20)

const filters = ref({
  inbound_number: '',
  status: null
})

const statusOptions = [
  { label: '전체', value: null },
  { label: '예정', value: 'scheduled' },
  { label: '도착', value: 'arrived' },
  { label: '진행중', value: 'receiving' },
  { label: '완료', value: 'completed' },
  { label: '취소', value: 'cancelled' }
]

const statusLabels = {
  scheduled: '예정',
  arrived: '도착',
  receiving: '진행중',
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

async function fetchInbounds() {
  loading.value = true
  try {
    const params = {
      page: currentPage.value,
      per_page: perPage.value,
      q: {}
    }

    if (filters.value.inbound_number) {
      params.q['inbound_number_cont'] = filters.value.inbound_number
    }
    if (filters.value.status) {
      params.q['status_eq'] = filters.value.status
    }

    const response = await api.get('/api/v1/inbounds', { params })
    inbounds.value = response.data.data
    totalRecords.value = response.data.meta?.total_count || 0
  } catch (error) {
    console.error('Failed to fetch inbounds:', error)
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  currentPage.value = 1
  fetchInbounds()
}

function handleReset() {
  filters.value = {
    inbound_number: '',
    status: null
  }
  currentPage.value = 1
  fetchInbounds()
}

function handlePageChange({ page, perPage: newPerPage }) {
  currentPage.value = page
  perPage.value = newPerPage
  fetchInbounds()
}

function openCreateDialog() {
  router.push({ name: 'inbound-create' })
}

onMounted(() => {
  fetchInbounds()
})
</script>
