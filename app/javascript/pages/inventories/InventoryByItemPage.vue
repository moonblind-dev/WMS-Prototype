<template>
  <div class="inventory-by-item">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">품목별 재고 조회</h1>
    </div>

    <SearchPanel @search="handleSearch" @reset="handleReset">
      <div class="form-field">
        <label class="form-label">품목코드</label>
        <InputText v-model="searchItemCode" placeholder="품목코드 입력" class="w-full" />
      </div>
    </SearchPanel>

    <div v-if="loading" class="card text-center py-8">
      <i class="pi pi-spin pi-spinner text-2xl"></i>
    </div>

    <div v-else-if="itemData" class="space-y-6">
      <div class="card">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">품목 정보</h2>
        <div class="grid grid-cols-2 md:grid-cols-4 gap-4">
          <div class="info-item">
            <span class="info-label">품목코드</span>
            <span class="info-value">{{ itemData.item.item_code }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">품목명</span>
            <span class="info-value">{{ itemData.item.name }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">단위</span>
            <span class="info-value">{{ itemData.item.unit }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">안전재고</span>
            <span class="info-value">{{ itemData.item.safety_stock }}</span>
          </div>
        </div>
      </div>

      <div class="card">
        <h2 class="text-lg font-semibold text-gray-700 mb-4">재고 현황</h2>
        <div class="grid grid-cols-2 md:grid-cols-4 gap-4 mb-6">
          <div class="stat-box">
            <span class="stat-label">총 재고</span>
            <span class="stat-value text-blue-600">{{ itemData.total_quantity }}</span>
          </div>
          <div class="stat-box">
            <span class="stat-label">할당 수량</span>
            <span class="stat-value text-orange-600">{{ itemData.total_allocated }}</span>
          </div>
          <div class="stat-box">
            <span class="stat-label">가용 재고</span>
            <span class="stat-value" :class="itemData.total_available > 0 ? 'text-green-600' : 'text-red-600'">
              {{ itemData.total_available }}
            </span>
          </div>
          <div class="stat-box">
            <span class="stat-label">보관 위치</span>
            <span class="stat-value text-purple-600">{{ itemData.locations.length }}</span>
          </div>
        </div>

        <h3 class="text-md font-semibold text-gray-600 mb-3">로케이션별 상세</h3>
        <DataTable :value="itemData.locations" responsiveLayout="scroll" class="p-datatable-sm">
          <Column field="location.location_code" header="로케이션" />
          <Column field="location.zone" header="존" />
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

    <div v-else-if="searched && !itemData" class="card text-center py-8">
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

const searchItemCode = ref('')
const itemData = ref(null)
const loading = ref(false)
const searched = ref(false)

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

async function handleSearch() {
  if (!searchItemCode.value) return

  loading.value = true
  searched.value = true
  itemData.value = null

  try {
    // 먼저 품목 조회
    const itemResponse = await api.get('/api/v1/items', {
      params: { q: { item_code_eq: searchItemCode.value } }
    })

    const items = itemResponse.data.data
    if (items && items.length > 0) {
      const response = await api.get('/api/v1/inventories/by_item', {
        params: { item_id: items[0].id }
      })
      itemData.value = response.data.data
    }
  } catch (error) {
    console.error('Failed to fetch inventory by item:', error)
  } finally {
    loading.value = false
  }
}

function handleReset() {
  searchItemCode.value = ''
  itemData.value = null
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
