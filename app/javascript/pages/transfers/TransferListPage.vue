<template>
  <div class="transfer-list">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">재고 이동 관리</h1>
      <Button
        label="이동 등록"
        icon="pi pi-plus"
        @click="goToCreate"
      />
    </div>

    <SearchPanel @search="handleSearch" @reset="handleReset">
      <div class="form-field">
        <label class="form-label">이동번호</label>
        <InputText v-model="filters.transferNumber" placeholder="이동번호" class="w-full" />
      </div>
      <div class="form-field">
        <label class="form-label">품목</label>
        <InputText v-model="filters.itemName" placeholder="품목명 또는 코드" class="w-full" />
      </div>
      <div class="form-field">
        <label class="form-label">출발 로케이션</label>
        <InputText v-model="filters.fromLocation" placeholder="로케이션 코드" class="w-full" />
      </div>
      <div class="form-field">
        <label class="form-label">도착 로케이션</label>
        <InputText v-model="filters.toLocation" placeholder="로케이션 코드" class="w-full" />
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
        :data="transfers"
        :total-records="totalRecords"
        :loading="loading"
        :per-page="perPage"
        :current-page="currentPage"
        @page-change="handlePageChange"
      >
        <Column field="transfer_number" header="이동번호" sortable style="width: 150px" />
        <Column field="item" header="품목" sortable>
          <template #body="{ data }">
            <div>
              <div class="font-semibold">{{ data.item?.code }}</div>
              <div class="text-sm text-gray-600">{{ data.item?.name }}</div>
            </div>
          </template>
        </Column>
        <Column field="from_location" header="출발 로케이션" sortable style="width: 150px">
          <template #body="{ data }">
            {{ data.from_location?.location_code }}
          </template>
        </Column>
        <Column field="to_location" header="도착 로케이션" sortable style="width: 150px">
          <template #body="{ data }">
            {{ data.to_location?.location_code }}
          </template>
        </Column>
        <Column field="quantity" header="수량" sortable style="width: 100px; text-align: right;">
          <template #body="{ data }">
            {{ data.quantity?.toLocaleString() }}
          </template>
        </Column>
        <Column field="lot_number" header="LOT" style="width: 120px">
          <template #body="{ data }">
            {{ data.lot_number || '-' }}
          </template>
        </Column>
        <Column field="status" header="상태" sortable style="width: 120px">
          <template #body="{ data }">
            <Tag :severity="getStatusSeverity(data.status)">
              {{ getStatusLabel(data.status) }}
            </Tag>
          </template>
        </Column>
        <Column field="requested_by" header="요청자" style="width: 120px">
          <template #body="{ data }">
            {{ data.requested_by?.name || '-' }}
          </template>
        </Column>
        <Column field="created_at" header="등록일" sortable style="width: 150px">
          <template #body="{ data }">
            {{ formatDateTime(data.created_at) }}
          </template>
        </Column>
        <Column header="작업" style="width: 200px">
          <template #body="{ data }">
            <div class="flex gap-2">
              <Button
                v-if="data.status === 'pending'"
                label="시작"
                size="small"
                severity="info"
                @click="startTransfer(data)"
              />
              <Button
                v-if="data.status === 'in_progress'"
                label="완료"
                size="small"
                severity="success"
                @click="goToExecute(data.id)"
              />
              <Button
                v-if="['pending', 'in_progress'].includes(data.status)"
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
import Dropdown from 'primevue/dropdown'
import Button from 'primevue/button'
import Column from 'primevue/column'
import Tag from 'primevue/tag'

const router = useRouter()
const confirm = useConfirm()
const toast = useToast()

const transfers = ref([])
const loading = ref(false)
const totalRecords = ref(0)
const currentPage = ref(1)
const perPage = ref(20)

const filters = ref({
  transferNumber: '',
  itemName: '',
  fromLocation: '',
  toLocation: '',
  status: null
})

const statusOptions = [
  { label: '전체', value: null },
  { label: '대기', value: 'pending' },
  { label: '진행중', value: 'in_progress' },
  { label: '완료', value: 'completed' },
  { label: '취소', value: 'cancelled' }
]

function getStatusLabel(status) {
  const labels = {
    pending: '대기',
    in_progress: '진행중',
    completed: '완료',
    cancelled: '취소'
  }
  return labels[status] || status
}

function getStatusSeverity(status) {
  const severities = {
    pending: 'warn',
    in_progress: 'info',
    completed: 'success',
    cancelled: 'danger'
  }
  return severities[status] || 'secondary'
}

function formatDateTime(datetime) {
  if (!datetime) return '-'
  return new Date(datetime).toLocaleString('ko-KR')
}

async function fetchTransfers() {
  loading.value = true
  try {
    const params = {
      page: currentPage.value,
      per_page: perPage.value,
      q: {}
    }

    if (filters.value.transferNumber) {
      params.q['transfer_number_cont'] = filters.value.transferNumber
    }
    if (filters.value.itemName) {
      params.q['item_code_or_item_name_cont'] = filters.value.itemName
    }
    if (filters.value.fromLocation) {
      params.q['from_location_code_cont'] = filters.value.fromLocation
    }
    if (filters.value.toLocation) {
      params.q['to_location_code_cont'] = filters.value.toLocation
    }
    if (filters.value.status) {
      params.q['status_eq'] = filters.value.status
    }

    const response = await api.get('/api/v1/transfers', { params })
    transfers.value = response.data.data
    totalRecords.value = response.data.meta?.total_count || 0
  } catch (error) {
    console.error('Failed to fetch transfers:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '재고 이동 목록 조회에 실패했습니다.',
      life: 3000
    })
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  currentPage.value = 1
  fetchTransfers()
}

function handleReset() {
  filters.value = {
    transferNumber: '',
    itemName: '',
    fromLocation: '',
    toLocation: '',
    status: null
  }
  currentPage.value = 1
  fetchTransfers()
}

function handlePageChange({ page, perPage: newPerPage }) {
  currentPage.value = page
  perPage.value = newPerPage
  fetchTransfers()
}

function goToCreate() {
  router.push({ name: 'transfer-create' })
}

function goToExecute(id) {
  router.push({ name: 'transfer-execute', params: { id } })
}

async function startTransfer(transfer) {
  try {
    await api.post(`/api/v1/transfers/${transfer.id}/start`)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '재고 이동이 시작되었습니다.',
      life: 3000
    })

    fetchTransfers()
  } catch (error) {
    console.error('Failed to start transfer:', error)

    const errorMessage = error.response?.data?.error || '재고 이동 시작에 실패했습니다.'
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: errorMessage,
      life: 5000
    })
  }
}

function confirmCancel(transfer) {
  confirm.require({
    message: `${transfer.transfer_number} 이동을 취소하시겠습니까?`,
    header: '취소 확인',
    icon: 'pi pi-exclamation-triangle',
    acceptLabel: '취소',
    rejectLabel: '아니오',
    accept: () => cancelTransfer(transfer.id)
  })
}

async function cancelTransfer(id) {
  try {
    await api.post(`/api/v1/transfers/${id}/cancel`)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '재고 이동이 취소되었습니다.',
      life: 3000
    })

    fetchTransfers()
  } catch (error) {
    console.error('Failed to cancel transfer:', error)

    const errorMessage = error.response?.data?.error || '재고 이동 취소에 실패했습니다.'
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: errorMessage,
      life: 5000
    })
  }
}

onMounted(() => {
  fetchTransfers()
})
</script>
