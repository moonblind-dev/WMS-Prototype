<template>
  <div class="adjustment-list">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">재고 조정 이력</h1>
      <Button
        label="조정 실행"
        icon="pi pi-plus"
        @click="goToCreate"
      />
    </div>

    <SearchPanel @search="handleSearch" @reset="handleReset">
      <div class="form-field">
        <label class="form-label">조정번호</label>
        <InputText v-model="filters.adjustmentNumber" placeholder="조정번호" class="w-full" />
      </div>
      <div class="form-field">
        <label class="form-label">품목</label>
        <InputText v-model="filters.itemName" placeholder="품목명 또는 코드" class="w-full" />
      </div>
      <div class="form-field">
        <label class="form-label">로케이션</label>
        <InputText v-model="filters.locationCode" placeholder="로케이션 코드" class="w-full" />
      </div>
      <div class="form-field">
        <label class="form-label">조정 사유</label>
        <Dropdown
          v-model="filters.reasonCode"
          :options="reasonOptions"
          optionLabel="label"
          optionValue="value"
          placeholder="전체"
          class="w-full"
        />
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
        :data="adjustments"
        :total-records="totalRecords"
        :loading="loading"
        :per-page="perPage"
        :current-page="currentPage"
        @page-change="handlePageChange"
      >
        <Column field="adjustment_number" header="조정번호" sortable style="width: 150px" />
        <Column field="item" header="품목" sortable>
          <template #body="{ data }">
            <div>
              <div class="font-semibold">{{ data.item?.code }}</div>
              <div class="text-sm text-gray-600">{{ data.item?.name }}</div>
            </div>
          </template>
        </Column>
        <Column field="location" header="로케이션" sortable style="width: 140px">
          <template #body="{ data }">
            {{ data.location?.location_code }}
          </template>
        </Column>
        <Column field="before_quantity" header="조정 전" sortable style="width: 100px; text-align: right;">
          <template #body="{ data }">
            {{ data.before_quantity?.toLocaleString() }}
          </template>
        </Column>
        <Column field="adjustment_quantity" header="조정량" sortable style="width: 100px; text-align: right;">
          <template #body="{ data }">
            <span :class="data.adjustment_quantity >= 0 ? 'text-green-600' : 'text-red-600'">
              {{ data.adjustment_quantity >= 0 ? '+' : '' }}{{ data.adjustment_quantity?.toLocaleString() }}
            </span>
          </template>
        </Column>
        <Column field="after_quantity" header="조정 후" sortable style="width: 100px; text-align: right;">
          <template #body="{ data }">
            {{ data.after_quantity?.toLocaleString() }}
          </template>
        </Column>
        <Column field="reason_code" header="사유" style="width: 120px">
          <template #body="{ data }">
            {{ getReasonLabel(data.reason_code) }}
          </template>
        </Column>
        <Column field="status" header="상태" sortable style="width: 100px">
          <template #body="{ data }">
            <Tag :severity="getStatusSeverity(data.status)">
              {{ getStatusLabel(data.status) }}
            </Tag>
          </template>
        </Column>
        <Column field="requested_by" header="요청자" style="width: 100px">
          <template #body="{ data }">
            {{ data.requested_by?.name || '-' }}
          </template>
        </Column>
        <Column field="created_at" header="등록일" sortable style="width: 150px">
          <template #body="{ data }">
            {{ formatDateTime(data.created_at) }}
          </template>
        </Column>
        <Column header="작업" style="width: 140px">
          <template #body="{ data }">
            <div class="flex gap-2">
              <Button
                v-if="data.status === 'pending' && data.requires_approval"
                label="승인"
                size="small"
                severity="success"
                @click="confirmApprove(data)"
              />
              <Button
                icon="pi pi-eye"
                size="small"
                severity="info"
                text
                @click="showDetail(data)"
              />
            </div>
          </template>
        </Column>
      </DataTableLazy>
    </div>

    <!-- Detail Dialog -->
    <Dialog v-model:visible="detailVisible" modal header="조정 상세" style="width: 600px">
      <div v-if="selectedAdjustment" class="space-y-4">
        <div class="grid grid-cols-2 gap-4">
          <div>
            <div class="text-sm text-gray-500">조정번호</div>
            <div class="font-semibold">{{ selectedAdjustment.adjustment_number }}</div>
          </div>
          <div>
            <div class="text-sm text-gray-500">상태</div>
            <Tag :severity="getStatusSeverity(selectedAdjustment.status)">
              {{ getStatusLabel(selectedAdjustment.status) }}
            </Tag>
          </div>
          <div>
            <div class="text-sm text-gray-500">품목</div>
            <div class="font-semibold">{{ selectedAdjustment.item?.name }}</div>
            <div class="text-sm text-gray-600">{{ selectedAdjustment.item?.code }}</div>
          </div>
          <div>
            <div class="text-sm text-gray-500">로케이션</div>
            <div class="font-semibold">{{ selectedAdjustment.location?.location_code }}</div>
          </div>
        </div>

        <div class="grid grid-cols-3 gap-4 p-4 bg-gray-50 rounded">
          <div class="text-center">
            <div class="text-sm text-gray-500">조정 전</div>
            <div class="text-xl font-bold">{{ selectedAdjustment.before_quantity }}</div>
          </div>
          <div class="text-center">
            <div class="text-sm text-gray-500">조정량</div>
            <div class="text-xl font-bold" :class="selectedAdjustment.adjustment_quantity >= 0 ? 'text-green-600' : 'text-red-600'">
              {{ selectedAdjustment.adjustment_quantity >= 0 ? '+' : '' }}{{ selectedAdjustment.adjustment_quantity }}
            </div>
          </div>
          <div class="text-center">
            <div class="text-sm text-gray-500">조정 후</div>
            <div class="text-xl font-bold text-blue-600">{{ selectedAdjustment.after_quantity }}</div>
          </div>
        </div>

        <div>
          <div class="text-sm text-gray-500 mb-1">조정 사유</div>
          <div class="font-semibold">{{ getReasonLabel(selectedAdjustment.reason_code) }}</div>
          <div v-if="selectedAdjustment.reason_detail" class="text-sm text-gray-700 mt-1">
            {{ selectedAdjustment.reason_detail }}
          </div>
        </div>

        <div v-if="selectedAdjustment.unit_price" class="grid grid-cols-2 gap-4">
          <div>
            <div class="text-sm text-gray-500">단가</div>
            <div class="font-semibold">{{ selectedAdjustment.unit_price?.toLocaleString() }}원</div>
          </div>
          <div>
            <div class="text-sm text-gray-500">조정 금액</div>
            <div class="font-semibold">{{ selectedAdjustment.total_value?.toLocaleString() }}원</div>
          </div>
        </div>

        <div class="grid grid-cols-2 gap-4 text-sm">
          <div>
            <div class="text-gray-500">요청자</div>
            <div>{{ selectedAdjustment.requested_by?.name }}</div>
            <div class="text-gray-500 text-xs">{{ formatDateTime(selectedAdjustment.created_at) }}</div>
          </div>
          <div v-if="selectedAdjustment.approved_by">
            <div class="text-gray-500">승인자</div>
            <div>{{ selectedAdjustment.approved_by?.name }}</div>
            <div class="text-gray-500 text-xs">{{ formatDateTime(selectedAdjustment.approved_at) }}</div>
          </div>
        </div>
      </div>
    </Dialog>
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
import Dropdown from 'primevue/dropdown'
import Button from 'primevue/button'
import Column from 'primevue/column'
import Tag from 'primevue/tag'
import Dialog from 'primevue/dialog'

const router = useRouter()
const confirm = useConfirm()
const toast = useToast()

const adjustments = ref([])
const loading = ref(false)
const totalRecords = ref(0)
const currentPage = ref(1)
const perPage = ref(20)

const filters = ref({
  adjustmentNumber: '',
  itemName: '',
  locationCode: '',
  reasonCode: null,
  status: null
})

const reasonOptions = [
  { label: '전체', value: null },
  { label: '실사 차이', value: 'physical_count' },
  { label: '파손', value: 'damage' },
  { label: '분실', value: 'theft' },
  { label: '기한 만료', value: 'expiry' },
  { label: '시스템 오류', value: 'system_error' },
  { label: '기타', value: 'other' }
]

const statusOptions = [
  { label: '전체', value: null },
  { label: '대기', value: 'pending' },
  { label: '승인', value: 'approved' },
  { label: '반려', value: 'rejected' },
  { label: '완료', value: 'completed' }
]

const detailVisible = ref(false)
const selectedAdjustment = ref(null)

function getReasonLabel(code) {
  const labels = {
    physical_count: '실사 차이',
    damage: '파손',
    theft: '분실',
    expiry: '기한 만료',
    system_error: '시스템 오류',
    other: '기타'
  }
  return labels[code] || code
}

function getStatusLabel(status) {
  const labels = {
    pending: '대기',
    approved: '승인',
    rejected: '반려',
    completed: '완료'
  }
  return labels[status] || status
}

function getStatusSeverity(status) {
  const severities = {
    pending: 'warn',
    approved: 'success',
    rejected: 'danger',
    completed: 'info'
  }
  return severities[status] || 'secondary'
}

function formatDateTime(datetime) {
  if (!datetime) return '-'
  return new Date(datetime).toLocaleString('ko-KR')
}

async function fetchAdjustments() {
  loading.value = true
  try {
    const params = {
      page: currentPage.value,
      per_page: perPage.value,
      q: {}
    }

    if (filters.value.adjustmentNumber) {
      params.q['adjustment_number_cont'] = filters.value.adjustmentNumber
    }
    if (filters.value.itemName) {
      params.q['item_code_or_item_name_cont'] = filters.value.itemName
    }
    if (filters.value.locationCode) {
      params.q['location_location_code_cont'] = filters.value.locationCode
    }
    if (filters.value.reasonCode) {
      params.q['reason_code_eq'] = filters.value.reasonCode
    }
    if (filters.value.status) {
      params.q['status_eq'] = filters.value.status
    }

    const response = await api.get('/api/v1/adjustments', { params })
    adjustments.value = response.data.data
    totalRecords.value = response.data.meta?.total_count || 0
  } catch (error) {
    console.error('Failed to fetch adjustments:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '조정 이력 조회에 실패했습니다.',
      life: 3000
    })
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  currentPage.value = 1
  fetchAdjustments()
}

function handleReset() {
  filters.value = {
    adjustmentNumber: '',
    itemName: '',
    locationCode: '',
    reasonCode: null,
    status: null
  }
  currentPage.value = 1
  fetchAdjustments()
}

function handlePageChange({ page, perPage: newPerPage }) {
  currentPage.value = page
  perPage.value = newPerPage
  fetchAdjustments()
}

function goToCreate() {
  router.push({ name: 'inventory-adjustment' })
}

function showDetail(adjustment) {
  selectedAdjustment.value = adjustment
  detailVisible.value = true
}

function confirmApprove(adjustment) {
  confirm.require({
    message: `${adjustment.adjustment_number} 조정을 승인하시겠습니까?`,
    header: '승인 확인',
    icon: 'pi pi-check-circle',
    acceptLabel: '승인',
    rejectLabel: '취소',
    accept: () => approveAdjustment(adjustment.id)
  })
}

async function approveAdjustment(id) {
  try {
    await api.post(`/api/v1/adjustments/${id}/approve`)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '조정이 승인되었습니다.',
      life: 3000
    })

    fetchAdjustments()
  } catch (error) {
    console.error('Failed to approve adjustment:', error)

    const errorMessage = error.response?.data?.error || '조정 승인에 실패했습니다.'
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: errorMessage,
      life: 5000
    })
  }
}

onMounted(() => {
  fetchAdjustments()
})
</script>
