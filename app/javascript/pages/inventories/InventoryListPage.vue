<template>
  <div class="inventory-list">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">재고 조회</h1>
      <Button
        label="재고 조정"
        icon="pi pi-pencil"
        @click="goToAdjustment"
      />
    </div>

    <SearchPanel @search="handleSearch" @reset="handleReset">
      <div class="form-field">
        <label class="form-label">품목코드</label>
        <InputText v-model="filters.item_code" placeholder="품목코드" class="w-full" />
      </div>
      <div class="form-field">
        <label class="form-label">품목명</label>
        <InputText v-model="filters.item_name" placeholder="품목명" class="w-full" />
      </div>
      <div class="form-field">
        <label class="form-label">로케이션</label>
        <InputText v-model="filters.location_code" placeholder="로케이션코드" class="w-full" />
      </div>
      <div class="form-field">
        <label class="form-label">재고 상태</label>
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
        :data="inventories"
        :total-records="totalRecords"
        :loading="loading"
        :per-page="perPage"
        :current-page="currentPage"
        @page-change="handlePageChange"
      >
        <Column field="item.item_code" header="품목코드" sortable />
        <Column field="item.name" header="품목명" sortable />
        <Column field="location.location_code" header="로케이션" sortable />
        <Column field="quantity" header="현재고" sortable>
          <template #body="{ data }">
            <span class="font-semibold">{{ data.quantity }}</span>
          </template>
        </Column>
        <Column field="allocated_quantity" header="할당수량" sortable />
        <Column header="가용재고">
          <template #body="{ data }">
            <span :class="{ 'text-red-600': data.available_quantity <= 0 }">
              {{ data.available_quantity }}
            </span>
          </template>
        </Column>
        <Column field="lot_number" header="로트번호" />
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

const inventories = ref([])
const loading = ref(false)
const totalRecords = ref(0)
const currentPage = ref(1)
const perPage = ref(20)

const filters = ref({
  item_code: '',
  item_name: '',
  location_code: '',
  status: null
})

const statusOptions = [
  { label: '전체', value: null },
  { label: '가용', value: 'available' },
  { label: '예약', value: 'reserved' },
  { label: '보류', value: 'hold' },
  { label: '불량', value: 'damaged' }
]

const statusLabels = {
  available: '가용',
  reserved: '예약',
  hold: '보류',
  damaged: '불량'
}

function getStatusLabel(status) {
  return statusLabels[status] || status
}

function getStatusSeverity(status) {
  const severities = {
    available: 'success',
    reserved: 'info',
    hold: 'warn',
    damaged: 'danger'
  }
  return severities[status] || 'secondary'
}

async function fetchInventories() {
  loading.value = true
  try {
    const params = {
      page: currentPage.value,
      per_page: perPage.value,
      q: {}
    }

    if (filters.value.item_code) {
      params.q['item_item_code_cont'] = filters.value.item_code
    }
    if (filters.value.item_name) {
      params.q['item_name_cont'] = filters.value.item_name
    }
    if (filters.value.location_code) {
      params.q['location_location_code_cont'] = filters.value.location_code
    }
    if (filters.value.status) {
      params.q['status_eq'] = filters.value.status
    }

    const response = await api.get('/api/v1/inventories', { params })
    inventories.value = response.data.data
    totalRecords.value = response.data.meta?.total_count || 0
  } catch (error) {
    console.error('Failed to fetch inventories:', error)
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  currentPage.value = 1
  fetchInventories()
}

function handleReset() {
  filters.value = {
    item_code: '',
    item_name: '',
    location_code: '',
    status: null
  }
  currentPage.value = 1
  fetchInventories()
}

function handlePageChange({ page, perPage: newPerPage }) {
  currentPage.value = page
  perPage.value = newPerPage
  fetchInventories()
}

function goToAdjustment() {
  router.push({ name: 'inventory-adjustment' })
}

onMounted(() => {
  fetchInventories()
})
</script>
