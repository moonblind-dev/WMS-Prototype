<template>
  <div class="inventory-by-location">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">로케이션별 재고 조회</h1>
    </div>

    <SearchPanel @search="handleSearch" @reset="handleReset">
      <div class="form-field">
        <label class="form-label">로케이션코드</label>
        <InputText v-model="searchLocationCode" placeholder="로케이션코드 입력" class="w-full" />
      </div>
    </SearchPanel>

    <div v-if="loading" class="card text-center py-8">
      <i class="pi pi-spin pi-spinner text-2xl"></i>
    </div>

    <div v-else-if="locationData" class="space-y-6">
      <div class="card">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">로케이션 정보</h2>
        <div class="grid grid-cols-2 md:grid-cols-4 gap-4">
          <div class="info-item">
            <span class="info-label">로케이션코드</span>
            <span class="info-value">{{ locationData.location.location_code }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">존</span>
            <span class="info-value">{{ locationData.location.zone }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">랙</span>
            <span class="info-value">{{ locationData.location.aisle }}-{{ locationData.location.rack }}-{{ locationData.location.level }}-{{ locationData.location.bin }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">타입</span>
            <span class="info-value">{{ getLocationTypeLabel(locationData.location.location_type) }}</span>
          </div>
        </div>
      </div>

      <div class="card">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">재고 현황</h2>
        <div class="grid grid-cols-2 md:grid-cols-4 gap-4 mb-6">
          <div class="stat-box">
            <span class="stat-label">총 재고</span>
            <span class="stat-value text-blue-600">{{ locationData.total_quantity }}</span>
          </div>
          <div class="stat-box">
            <span class="stat-label">할당 수량</span>
            <span class="stat-value text-orange-600">{{ locationData.total_allocated }}</span>
          </div>
          <div class="stat-box">
            <span class="stat-label">가용 재고</span>
            <span class="stat-value" :class="locationData.total_available > 0 ? 'text-green-600' : 'text-red-600'">
              {{ locationData.total_available }}
            </span>
          </div>
          <div class="stat-box">
            <span class="stat-label">보관 품목</span>
            <span class="stat-value text-purple-600">{{ locationData.inventories.length }}</span>
          </div>
        </div>

        <h3 class="text-md font-semibold text-gray-600 mb-3">품목별 상세</h3>
        <DataTable :value="locationData.inventories" responsiveLayout="scroll" class="p-datatable-sm">
          <Column field="item.item_code" header="품목코드" />
          <Column field="item.name" header="품목명" />
          <Column field="quantity" header="수량" />
          <Column field="allocated_quantity" header="할당" />
          <Column field="available_quantity" header="가용" />
          <Column field="lot_number" header="로트번호">
            <template #body="{ data }">
              {{ data.lot_number || '-' }}
            </template>
          </Column>
          <Column field="status" header="상태">
            <template #body="{ data }">
              <Tag :severity="getStatusSeverity(data.status)">
                {{ getStatusLabel(data.status) }}
              </Tag>
            </template>
          </Column>
        </DataTable>
      </div>
    </div>

    <div v-else-if="searched && !locationData" class="card text-center py-8">
      <i class="pi pi-inbox text-4xl text-gray-400 mb-4"></i>
      <p class="text-gray-600">검색 결과가 없습니다.</p>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import api from '@/services/api'
import SearchPanel from '@/components/common/SearchPanel.vue'
import InputText from 'primevue/inputtext'
import DataTable from 'primevue/datatable'
import Column from 'primevue/column'
import Tag from 'primevue/tag'

const searchLocationCode = ref('')
const locationData = ref(null)
const loading = ref(false)
const searched = ref(false)

const statusLabels = {
  available: '가용',
  reserved: '예약',
  hold: '보류',
  damaged: '불량'
}

const locationTypeLabels = {
  general: '일반',
  fast_mover: '빈출',
  bulk: '벌크',
  inspection: '검수',
  defect: '불량'
}

function getStatusLabel(status) {
  return statusLabels[status] || status
}

function getLocationTypeLabel(type) {
  return locationTypeLabels[type] || type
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

async function handleSearch() {
  if (!searchLocationCode.value) return

  loading.value = true
  searched.value = true
  locationData.value = null

  try {
    // 먼저 로케이션 조회
    const locationResponse = await api.get('/api/v1/locations', {
      params: { q: { location_code_eq: searchLocationCode.value } }
    })

    const locations = locationResponse.data.data
    if (locations && locations.length > 0) {
      const response = await api.get('/api/v1/inventories/by_location', {
        params: { location_id: locations[0].id }
      })
      locationData.value = response.data.data
    }
  } catch (error) {
    console.error('Failed to fetch inventory by location:', error)
  } finally {
    loading.value = false
  }
}

function handleReset() {
  searchLocationCode.value = ''
  locationData.value = null
  searched.value = false
}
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

.stat-box {
  background: #f8fafc;
  padding: 1rem;
  border-radius: 0.5rem;
  text-align: center;
}

.stat-box .stat-label {
  display: block;
  font-size: 0.875rem;
  color: #6b7280;
  margin-bottom: 0.5rem;
}

.stat-box .stat-value {
  font-size: 1.5rem;
  font-weight: 700;
}
</style>
