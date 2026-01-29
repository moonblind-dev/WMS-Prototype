<template>
  <div class="location-list">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">로케이션 관리</h1>
      <Button label="신규 로케이션" icon="pi pi-plus" @click="goToCreate" />
    </div>

    <div class="card">
      <DataTableLazy
        :data="locations"
        :total-records="totalRecords"
        :loading="loading"
        :per-page="perPage"
        :current-page="currentPage"
        @page-change="handlePageChange"
      >
        <Column field="location_code" header="로케이션코드" sortable />
        <Column field="barcode" header="바코드" />
        <Column field="zone" header="존" sortable />
        <Column field="aisle" header="통로" />
        <Column field="rack" header="랙" />
        <Column field="level" header="단" />
        <Column field="bin" header="빈" />
        <Column field="location_type" header="타입">
          <template #body="{ data }">
            <Tag :severity="getTypeSeverity(data.location_type)">
              {{ getTypeLabel(data.location_type) }}
            </Tag>
          </template>
        </Column>
        <Column field="active" header="상태">
          <template #body="{ data }">
            <Tag :severity="data.active ? 'success' : 'danger'">
              {{ data.active ? '활성' : '비활성' }}
            </Tag>
          </template>
        </Column>
        <Column header="액션" style="width: 100px">
          <template #body="{ data }">
            <Button
              icon="pi pi-pencil"
              size="small"
              text
              @click="goToEdit(data.id)"
            />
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
import DataTableLazy from '@/components/common/DataTableLazy.vue'
import Button from 'primevue/button'
import Column from 'primevue/column'
import Tag from 'primevue/tag'

const router = useRouter()

const locations = ref([])
const loading = ref(false)
const totalRecords = ref(0)
const currentPage = ref(1)
const perPage = ref(20)

const typeLabels = {
  general: '일반',
  fast_mover: '피킹',
  bulk: '벌크',
  defect: '불량',
  inspection: '검수'
}

function getTypeLabel(type) {
  return typeLabels[type] || type
}

function getTypeSeverity(type) {
  const severities = {
    general: 'secondary',
    fast_mover: 'success',
    bulk: 'info',
    defect: 'danger',
    inspection: 'warn'
  }
  return severities[type] || 'secondary'
}

async function fetchLocations() {
  loading.value = true
  try {
    const response = await api.get('/api/v1/locations', {
      params: { page: currentPage.value, per_page: perPage.value }
    })
    locations.value = response.data.data
    totalRecords.value = response.data.meta?.total_count || 0
  } catch (error) {
    console.error('Failed to fetch locations:', error)
  } finally {
    loading.value = false
  }
}

function handlePageChange({ page, perPage: newPerPage }) {
  currentPage.value = page
  perPage.value = newPerPage
  fetchLocations()
}

function goToCreate() {
  router.push({ name: 'location-create' })
}

function goToEdit(id) {
  router.push({ name: 'location-edit', params: { id } })
}

onMounted(() => {
  fetchLocations()
})
</script>
