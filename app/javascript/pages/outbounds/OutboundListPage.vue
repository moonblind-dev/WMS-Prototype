<template>
  <div class="outbound-list">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">출고 관리</h1>
      <Button label="신규 출고" icon="pi pi-plus" @click="goToCreate" />
    </div>

    <SearchPanel @search="handleSearch" @reset="handleReset">
      <div class="form-field">
        <label class="form-label">출고번호</label>
        <InputText v-model="filters.outbound_number" placeholder="출고번호" class="w-full" />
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
        :data="outbounds"
        :total-records="totalRecords"
        :loading="loading"
        :per-page="perPage"
        :current-page="currentPage"
        @page-change="handlePageChange"
      >
        <Column field="outbound_number" header="출고번호" sortable>
          <template #body="{ data }">
            <router-link :to="`/outbounds/${data.id}`" class="text-blue-600 hover:underline">
              {{ data.outbound_number }}
            </router-link>
          </template>
        </Column>
        <Column field="partner.name" header="고객" sortable />
        <Column field="expected_date" header="출고예정일" sortable />
        <Column field="priority" header="우선순위">
          <template #body="{ data }">
            <Tag :severity="getPrioritySeverity(data.priority)">
              {{ data.priority }}
            </Tag>
          </template>
        </Column>
        <Column field="total_quantity" header="주문수량" />
        <Column field="picked_quantity" header="피킹수량" />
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

const outbounds = ref([])
const loading = ref(false)
const totalRecords = ref(0)
const currentPage = ref(1)
const perPage = ref(20)

const filters = ref({
  outbound_number: '',
  status: null
})

const statusOptions = [
  { label: '전체', value: null },
  { label: '접수', value: 'received' },
  { label: '할당', value: 'allocated' },
  { label: '피킹중', value: 'picking' },
  { label: '피킹완료', value: 'picked' },
  { label: '포장중', value: 'packing' },
  { label: '포장완료', value: 'packed' },
  { label: '출하', value: 'shipped' },
  { label: '취소', value: 'cancelled' }
]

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

function getPrioritySeverity(priority) {
  if (priority <= 3) return 'danger'
  if (priority <= 5) return 'warn'
  return 'secondary'
}

async function fetchOutbounds() {
  loading.value = true
  try {
    const params = {
      page: currentPage.value,
      per_page: perPage.value,
      q: {}
    }

    if (filters.value.outbound_number) {
      params.q['outbound_number_cont'] = filters.value.outbound_number
    }
    if (filters.value.status) {
      params.q['status_eq'] = filters.value.status
    }

    const response = await api.get('/api/v1/outbounds', { params })
    outbounds.value = response.data.data
    totalRecords.value = response.data.meta?.total_count || 0
  } catch (error) {
    console.error('Failed to fetch outbounds:', error)
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  currentPage.value = 1
  fetchOutbounds()
}

function handleReset() {
  filters.value = {
    outbound_number: '',
    status: null
  }
  currentPage.value = 1
  fetchOutbounds()
}

function handlePageChange({ page, perPage: newPerPage }) {
  currentPage.value = page
  perPage.value = newPerPage
  fetchOutbounds()
}

function goToCreate() {
  router.push({ name: 'outbound-create' })
}

onMounted(() => {
  fetchOutbounds()
})
</script>
