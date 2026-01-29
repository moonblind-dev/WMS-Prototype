<template>
  <div class="transaction-history">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">입출고 이력</h1>
      <Button
        label="엑셀 다운로드"
        icon="pi pi-download"
        severity="secondary"
        @click="exportToExcel"
        :disabled="transactions.length === 0"
      />
    </div>

    <!-- 탭 메뉴 -->
    <div class="card mb-4">
      <TabView v-model:activeIndex="activeTab" @tab-change="handleTabChange">
        <TabPanel header="전체 이력">
          <template #header>
            <span class="flex items-center gap-2">
              <i class="pi pi-list"></i>
              <span>전체 이력</span>
            </span>
          </template>
        </TabPanel>
        <TabPanel header="입고 이력">
          <template #header>
            <span class="flex items-center gap-2">
              <i class="pi pi-arrow-down"></i>
              <span>입고 이력</span>
            </span>
          </template>
        </TabPanel>
        <TabPanel header="출고 이력">
          <template #header>
            <span class="flex items-center gap-2">
              <i class="pi pi-arrow-up"></i>
              <span>출고 이력</span>
            </span>
          </template>
        </TabPanel>
      </TabView>
    </div>

    <!-- 검색 필터 -->
    <SearchPanel @search="handleSearch" @reset="handleReset">
      <div class="form-field">
        <label class="form-label">기간</label>
        <Calendar
          v-model="filters.dateRange"
          selectionMode="range"
          dateFormat="yy-mm-dd"
          placeholder="시작일 ~ 종료일"
          class="w-full"
          :showIcon="true"
        />
      </div>
      <div class="form-field">
        <label class="form-label">품목</label>
        <Dropdown
          v-model="filters.item_id"
          :options="items"
          optionLabel="name"
          optionValue="id"
          placeholder="전체"
          class="w-full"
          filter
          showClear
        >
          <template #option="{ option }">
            <div>
              <div>{{ option.name }}</div>
              <small class="text-gray-500">{{ option.item_code }}</small>
            </div>
          </template>
        </Dropdown>
      </div>
      <div class="form-field">
        <label class="form-label">거래처</label>
        <Dropdown
          v-model="filters.partner_id"
          :options="partners"
          optionLabel="name"
          optionValue="id"
          placeholder="전체"
          class="w-full"
          filter
          showClear
        />
      </div>
    </SearchPanel>

    <!-- 통계 카드 -->
    <div class="grid grid-cols-1 md:grid-cols-4 gap-4 mb-6">
      <div class="card bg-blue-50">
        <div class="flex items-center justify-between">
          <div>
            <div class="text-sm text-gray-600 mb-1">총 입고</div>
            <div class="text-2xl font-bold text-blue-600">{{ summary.total_inbound }}</div>
          </div>
          <i class="pi pi-arrow-down text-3xl text-blue-600"></i>
        </div>
      </div>
      <div class="card bg-green-50">
        <div class="flex items-center justify-between">
          <div>
            <div class="text-sm text-gray-600 mb-1">총 출고</div>
            <div class="text-2xl font-bold text-green-600">{{ summary.total_outbound }}</div>
          </div>
          <i class="pi pi-arrow-up text-3xl text-green-600"></i>
        </div>
      </div>
      <div class="card bg-purple-50">
        <div class="flex items-center justify-between">
          <div>
            <div class="text-sm text-gray-600 mb-1">입고 품목 수</div>
            <div class="text-2xl font-bold text-purple-600">{{ summary.inbound_quantity }}</div>
          </div>
          <i class="pi pi-box text-3xl text-purple-600"></i>
        </div>
      </div>
      <div class="card bg-orange-50">
        <div class="flex items-center justify-between">
          <div>
            <div class="text-sm text-gray-600 mb-1">출고 품목 수</div>
            <div class="text-2xl font-bold text-orange-600">{{ summary.outbound_quantity }}</div>
          </div>
          <i class="pi pi-shopping-cart text-3xl text-orange-600"></i>
        </div>
      </div>
    </div>

    <!-- 이력 테이블 -->
    <div class="card">
      <DataTable
        :value="transactions"
        :loading="loading"
        responsiveLayout="scroll"
        paginator
        :rows="20"
        :totalRecords="totalRecords"
      >
        <Column field="date" header="일자" sortable style="width: 120px">
          <template #body="{ data }">
            {{ formatDate(data.date) }}
          </template>
        </Column>
        <Column field="type" header="구분" style="width: 100px">
          <template #body="{ data }">
            <Tag :severity="data.type === 'inbound' ? 'info' : 'success'">
              {{ data.type === 'inbound' ? '입고' : '출고' }}
            </Tag>
          </template>
        </Column>
        <Column field="number" header="번호" sortable>
          <template #body="{ data }">
            <router-link
              :to="getDetailLink(data)"
              class="text-blue-600 hover:underline"
            >
              {{ data.number }}
            </router-link>
          </template>
        </Column>
        <Column field="partner_name" header="거래처" sortable />
        <Column field="item_code" header="품목코드" sortable />
        <Column field="item_name" header="품목명" sortable />
        <Column field="quantity" header="수량" sortable style="width: 100px">
          <template #body="{ data }">
            <span class="font-semibold">{{ data.quantity }}</span>
          </template>
        </Column>
        <Column field="location_code" header="로케이션" />
        <Column field="status" header="상태" style="width: 100px">
          <template #body="{ data }">
            <Tag :severity="getStatusSeverity(data.status)">
              {{ getStatusLabel(data.status) }}
            </Tag>
          </template>
        </Column>
      </DataTable>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import SearchPanel from '@/components/common/SearchPanel.vue'
import TabView from 'primevue/tabview'
import TabPanel from 'primevue/tabpanel'
import Calendar from 'primevue/calendar'
import Dropdown from 'primevue/dropdown'
import Button from 'primevue/button'
import DataTable from 'primevue/datatable'
import Column from 'primevue/column'
import Tag from 'primevue/tag'

const router = useRouter()
const toast = useToast()

const activeTab = ref(0)
const transactions = ref([])
const loading = ref(false)
const totalRecords = ref(0)

const items = ref([])
const partners = ref([])

const filters = ref({
  dateRange: [new Date(new Date().setDate(new Date().getDate() - 30)), new Date()],
  item_id: null,
  partner_id: null
})

const summary = ref({
  total_inbound: 0,
  total_outbound: 0,
  inbound_quantity: 0,
  outbound_quantity: 0
})

const transactionType = computed(() => {
  if (activeTab.value === 1) return 'inbound'
  if (activeTab.value === 2) return 'outbound'
  return null
})

async function fetchTransactions() {
  loading.value = true
  try {
    // 입고 이력
    const inboundPromise = fetchInbounds()
    // 출고 이력
    const outboundPromise = fetchOutbounds()

    const [inbounds, outbounds] = await Promise.all([inboundPromise, outboundPromise])

    // 데이터 병합 및 정렬
    let allTransactions = [...inbounds, ...outbounds]

    // 탭별 필터링
    if (transactionType.value === 'inbound') {
      allTransactions = inbounds
    } else if (transactionType.value === 'outbound') {
      allTransactions = outbounds
    }

    // 날짜순 정렬 (최신순)
    allTransactions.sort((a, b) => new Date(b.date) - new Date(a.date))

    transactions.value = allTransactions
    totalRecords.value = allTransactions.length

    // 통계 계산
    calculateSummary(inbounds, outbounds)
  } catch (error) {
    console.error('Failed to fetch transactions:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '이력 조회에 실패했습니다.',
      life: 3000
    })
  } finally {
    loading.value = false
  }
}

async function fetchInbounds() {
  try {
    const params = {
      per_page: 1000,
      q: {}
    }

    if (filters.value.dateRange && filters.value.dateRange[0]) {
      const startDate = formatDateForAPI(filters.value.dateRange[0])
      const endDate = filters.value.dateRange[1]
        ? formatDateForAPI(filters.value.dateRange[1])
        : formatDateForAPI(new Date())

      params.q['expected_date_gteq'] = startDate
      params.q['expected_date_lteq'] = endDate
    }

    if (filters.value.partner_id) {
      params.q['partner_id_eq'] = filters.value.partner_id
    }

    const response = await api.get('/api/v1/inbounds', { params })
    const inbounds = response.data.data || []

    // 각 입고의 상세 정보를 가져와야 라인 정보를 얻을 수 있음
    const transactions = []
    for (const inbound of inbounds) {
      try {
        // 상세 정보 조회
        const detailResponse = await api.get(`/api/v1/inbounds/${inbound.id}`)
        const inboundDetail = detailResponse.data.data

        if (!inboundDetail.lines || inboundDetail.lines.length === 0) {
          // 라인이 없으면 입고 자체를 하나의 항목으로 추가
          transactions.push({
            type: 'inbound',
            date: inbound.received_date || inbound.expected_date,
            number: inbound.inbound_number,
            id: inbound.id,
            partner_name: inbound.partner?.name || '-',
            item_code: '-',
            item_name: '-',
            quantity: inbound.total_quantity || 0,
            location_code: '-',
            status: inbound.status
          })
          continue
        }

        // 라인별로 변환
        for (const line of inboundDetail.lines) {
          if (filters.value.item_id && line.item_id !== filters.value.item_id) {
            continue
          }

          transactions.push({
            type: 'inbound',
            date: inbound.received_date || inbound.expected_date,
            number: inbound.inbound_number,
            id: inbound.id,
            partner_name: inbound.partner?.name || '-',
            item_code: line.item?.item_code || '-',
            item_name: line.item?.name || '-',
            quantity: line.received_quantity || line.expected_quantity,
            location_code: line.location?.location_code || '-',
            status: inbound.status
          })
        }
      } catch (error) {
        console.error(`Failed to fetch inbound detail ${inbound.id}:`, error)
      }
    }

    return transactions
  } catch (error) {
    console.error('Failed to fetch inbounds:', error)
    return []
  }
}

async function fetchOutbounds() {
  try {
    const params = {
      per_page: 1000,
      q: {}
    }

    if (filters.value.dateRange && filters.value.dateRange[0]) {
      const startDate = formatDateForAPI(filters.value.dateRange[0])
      const endDate = filters.value.dateRange[1]
        ? formatDateForAPI(filters.value.dateRange[1])
        : formatDateForAPI(new Date())

      params.q['expected_date_gteq'] = startDate
      params.q['expected_date_lteq'] = endDate
    }

    if (filters.value.partner_id) {
      params.q['partner_id_eq'] = filters.value.partner_id
    }

    const response = await api.get('/api/v1/outbounds', { params })
    const outbounds = response.data.data || []

    // 각 출고의 상세 정보를 가져와야 라인 정보를 얻을 수 있음
    const transactions = []
    for (const outbound of outbounds) {
      try {
        // 상세 정보 조회
        const detailResponse = await api.get(`/api/v1/outbounds/${outbound.id}`)
        const outboundDetail = detailResponse.data.data

        if (!outboundDetail.outbound_lines || outboundDetail.outbound_lines.length === 0) {
          // 라인이 없으면 출고 자체를 하나의 항목으로 추가
          transactions.push({
            type: 'outbound',
            date: outbound.shipped_date || outbound.expected_date,
            number: outbound.outbound_number,
            id: outbound.id,
            partner_name: outbound.partner?.name || '-',
            item_code: '-',
            item_name: '-',
            quantity: outbound.total_quantity || 0,
            location_code: '-',
            status: outbound.status
          })
          continue
        }

        // 라인별로 변환
        for (const line of outboundDetail.outbound_lines) {
          if (filters.value.item_id && line.item_id !== filters.value.item_id) {
            continue
          }

          transactions.push({
            type: 'outbound',
            date: outbound.shipped_date || outbound.expected_date,
            number: outbound.outbound_number,
            id: outbound.id,
            partner_name: outbound.partner?.name || '-',
            item_code: line.item?.item_code || '-',
            item_name: line.item?.name || '-',
            quantity: line.picked_quantity || line.ordered_quantity,
            location_code: line.location?.location_code || '-',
            status: outbound.status
          })
        }
      } catch (error) {
        console.error(`Failed to fetch outbound detail ${outbound.id}:`, error)
      }
    }

    return transactions
  } catch (error) {
    console.error('Failed to fetch outbounds:', error)
    return []
  }
}

function calculateSummary(inbounds, outbounds) {
  summary.value = {
    total_inbound: inbounds.length,
    total_outbound: outbounds.length,
    inbound_quantity: inbounds.reduce((sum, t) => sum + (t.quantity || 0), 0),
    outbound_quantity: outbounds.reduce((sum, t) => sum + (t.quantity || 0), 0)
  }
}

async function fetchItems() {
  try {
    const response = await api.get('/api/v1/items', {
      params: { per_page: 1000 }
    })
    items.value = response.data.data || []
  } catch (error) {
    console.error('Failed to fetch items:', error)
  }
}

async function fetchPartners() {
  try {
    const response = await api.get('/api/v1/partners', {
      params: { per_page: 1000 }
    })
    partners.value = response.data.data || []
  } catch (error) {
    console.error('Failed to fetch partners:', error)
  }
}

function handleTabChange() {
  fetchTransactions()
}

function handleSearch() {
  fetchTransactions()
}

function handleReset() {
  filters.value = {
    dateRange: [new Date(new Date().setDate(new Date().getDate() - 30)), new Date()],
    item_id: null,
    partner_id: null
  }
  fetchTransactions()
}

function getDetailLink(transaction) {
  if (transaction.type === 'inbound') {
    return `/inbounds/${transaction.id}`
  } else {
    return `/outbounds/${transaction.id}`
  }
}

function getStatusLabel(status) {
  const labels = {
    // Inbound
    scheduled: '예정',
    arrived: '도착',
    receiving: '검수중',
    completed: '완료',
    cancelled: '취소',
    // Outbound
    received: '접수',
    allocated: '할당',
    picking: '피킹중',
    picked: '피킹완료',
    packing: '포장중',
    packed: '포장완료',
    shipped: '출하'
  }
  return labels[status] || status
}

function getStatusSeverity(status) {
  const severities = {
    scheduled: 'info',
    arrived: 'warn',
    receiving: 'warn',
    completed: 'success',
    cancelled: 'danger',
    received: 'info',
    allocated: 'info',
    picking: 'warn',
    picked: 'warn',
    packing: 'warn',
    packed: 'success',
    shipped: 'success'
  }
  return severities[status] || 'secondary'
}

function formatDate(date) {
  if (!date) return '-'
  return new Date(date).toLocaleDateString('ko-KR')
}

function formatDateForAPI(date) {
  return date.toISOString().split('T')[0]
}

function exportToExcel() {
  // CSV 형식으로 내보내기
  const headers = ['일자', '구분', '번호', '거래처', '품목코드', '품목명', '수량', '로케이션', '상태']
  const rows = transactions.value.map(t => [
    formatDate(t.date),
    t.type === 'inbound' ? '입고' : '출고',
    t.number,
    t.partner_name,
    t.item_code,
    t.item_name,
    t.quantity,
    t.location_code,
    getStatusLabel(t.status)
  ])

  let csvContent = '\uFEFF' // UTF-8 BOM
  csvContent += headers.join(',') + '\n'
  csvContent += rows.map(row => row.join(',')).join('\n')

  const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' })
  const link = document.createElement('a')
  const url = URL.createObjectURL(blob)
  link.setAttribute('href', url)
  link.setAttribute('download', `입출고이력_${new Date().toISOString().split('T')[0]}.csv`)
  link.style.visibility = 'hidden'
  document.body.appendChild(link)
  link.click()
  document.body.removeChild(link)

  toast.add({
    severity: 'success',
    summary: '성공',
    detail: 'CSV 파일이 다운로드되었습니다.',
    life: 3000
  })
}

onMounted(async () => {
  await Promise.all([
    fetchItems(),
    fetchPartners()
  ])
  fetchTransactions()
})
</script>

<style scoped>
.form-field {
  display: flex;
  flex-direction: column;
}

.form-label {
  font-weight: 600;
  margin-bottom: 0.5rem;
  color: #374151;
}
</style>
