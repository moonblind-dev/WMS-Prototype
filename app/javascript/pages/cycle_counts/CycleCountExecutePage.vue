<template>
  <div class="cycle-count-execute">
    <div class="flex items-center gap-4 mb-6">
      <Button icon="pi pi-arrow-left" severity="secondary" text @click="goBack" />
      <h1 class="text-2xl font-bold text-gray-800">실사 진행</h1>
    </div>

    <div v-if="!cycleCount" class="card">
      <div class="text-center py-8">
        <i class="pi pi-spin pi-spinner text-4xl text-gray-400"></i>
        <p class="text-gray-600 mt-4">실사 정보를 불러오는 중...</p>
      </div>
    </div>

    <template v-else>
      <!-- 실사 정보 -->
      <div class="card mb-4">
        <div class="flex justify-between items-start mb-4">
          <div>
            <h2 class="text-xl font-semibold">{{ cycleCount.count_number }}</h2>
            <div class="text-sm text-gray-600 mt-1">
              실사 일자: {{ formatDate(cycleCount.count_date) }}
            </div>
            <div v-if="cycleCount.location" class="text-sm text-gray-600">
              로케이션: {{ cycleCount.location.location_code }}
            </div>
          </div>
          <Tag :severity="getStatusSeverity(cycleCount.status)">
            {{ getStatusLabel(cycleCount.status) }}
          </Tag>
        </div>

        <!-- 진행 상황 -->
        <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div class="p-4 border rounded">
            <div class="text-sm text-gray-500 mb-1">전체</div>
            <div class="text-2xl font-bold">{{ totalLines }}</div>
          </div>
          <div class="p-4 border rounded">
            <div class="text-sm text-gray-500 mb-1">완료</div>
            <div class="text-2xl font-bold text-green-600">{{ countedLines }}</div>
          </div>
          <div class="p-4 border rounded">
            <div class="text-sm text-gray-500 mb-1">미완료</div>
            <div class="text-2xl font-bold text-orange-600">{{ pendingLines }}</div>
          </div>
        </div>
      </div>

      <!-- 바코드 스캔 영역 -->
      <div v-if="cycleCount.status === 'in_progress'" class="card mb-4">
        <h3 class="text-lg font-semibold mb-4">재고 스캔</h3>

        <div class="mb-4 p-4 bg-blue-50 rounded-lg">
          <div class="flex items-center gap-2 text-sm text-blue-800">
            <i class="pi pi-info-circle"></i>
            <span>품목 바코드를 스캔하여 실사를 진행하세요</span>
          </div>
        </div>

        <div class="form-field">
          <label class="form-label">품목 바코드</label>
          <BarcodeInput
            v-model="scanCode"
            placeholder="품목 바코드 스캔"
            @scan="handleItemScan"
          />
        </div>

        <!-- 선택된 라인 -->
        <div v-if="selectedLine" class="mt-4 p-4 border-2 border-blue-500 rounded-lg bg-blue-50">
          <div class="flex justify-between items-start mb-4">
            <div>
              <div class="font-semibold text-lg">{{ selectedLine.inventory?.item?.code }}</div>
              <div class="text-gray-600">{{ selectedLine.inventory?.item?.name }}</div>
              <div class="text-sm text-gray-500 mt-1">
                LOT: {{ selectedLine.inventory?.lot_number || '-' }} |
                로케이션: {{ selectedLine.inventory?.location?.location_code }}
              </div>
            </div>
            <Tag :severity="getLineStatusSeverity(selectedLine.status)">
              {{ getLineStatusLabel(selectedLine.status) }}
            </Tag>
          </div>

          <div class="grid grid-cols-2 gap-4 mb-4">
            <div class="p-3 bg-white rounded border">
              <div class="text-sm text-gray-500 mb-1">예상 수량</div>
              <div class="text-2xl font-bold">{{ selectedLine.expected_quantity }}</div>
            </div>
            <div class="p-3 bg-white rounded border">
              <div class="text-sm text-gray-500 mb-1">실사 수량</div>
              <InputNumber
                v-model="countedQuantity"
                :min="0"
                showButtons
                class="w-full"
                @keydown.enter="submitCount"
              />
            </div>
          </div>

          <div v-if="countedQuantity !== null" class="mb-4">
            <div class="flex items-center gap-2 p-3 rounded" :class="differenceClass">
              <i :class="differenceIcon"></i>
              <span class="font-semibold">
                차이: {{ difference > 0 ? '+' : '' }}{{ difference }}
              </span>
            </div>
          </div>

          <div class="flex gap-2">
            <Button
              label="취소"
              severity="secondary"
              @click="cancelSelection"
              class="flex-1"
            />
            <Button
              label="실사 완료"
              icon="pi pi-check"
              @click="submitCount"
              :loading="counting"
              :disabled="countedQuantity === null"
              class="flex-1"
            />
          </div>
        </div>
      </div>

      <!-- 실사 라인 목록 -->
      <div class="card">
        <div class="flex justify-between items-center mb-4">
          <h3 class="text-lg font-semibold">실사 목록</h3>
          <Button
            v-if="cycleCount.status === 'in_progress' && allLinesCounted"
            label="실사 완료"
            icon="pi pi-check"
            severity="success"
            @click="confirmComplete"
          />
        </div>

        <div class="overflow-auto">
          <table class="w-full text-sm">
            <thead class="bg-gray-50">
              <tr>
                <th class="px-4 py-2 text-left">품목</th>
                <th class="px-4 py-2 text-left">로케이션</th>
                <th class="px-4 py-2 text-left">LOT</th>
                <th class="px-4 py-2 text-right">예상</th>
                <th class="px-4 py-2 text-right">실사</th>
                <th class="px-4 py-2 text-right">차이</th>
                <th class="px-4 py-2 text-center">상태</th>
              </tr>
            </thead>
            <tbody>
              <tr
                v-for="line in lines"
                :key="line.id"
                class="border-t hover:bg-gray-50 cursor-pointer"
                :class="{ 'bg-blue-50': selectedLine?.id === line.id }"
                @click="selectLine(line)"
              >
                <td class="px-4 py-2">
                  <div class="font-medium">{{ line.inventory?.item?.code }}</div>
                  <div class="text-gray-600 text-xs">{{ line.inventory?.item?.name }}</div>
                </td>
                <td class="px-4 py-2">{{ line.inventory?.location?.location_code }}</td>
                <td class="px-4 py-2">{{ line.inventory?.lot_number || '-' }}</td>
                <td class="px-4 py-2 text-right">{{ line.expected_quantity }}</td>
                <td class="px-4 py-2 text-right font-semibold">
                  {{ line.counted_quantity !== null ? line.counted_quantity : '-' }}
                </td>
                <td class="px-4 py-2 text-right">
                  <span v-if="line.counted_quantity !== null" :class="getDifferenceColor(line.difference)">
                    {{ line.difference > 0 ? '+' : '' }}{{ line.difference }}
                  </span>
                  <span v-else>-</span>
                </td>
                <td class="px-4 py-2 text-center">
                  <Tag :severity="getLineStatusSeverity(line.status)">
                    {{ getLineStatusLabel(line.status) }}
                  </Tag>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </template>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useConfirm } from 'primevue/useconfirm'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import BarcodeInput from '@/components/common/BarcodeInput.vue'
import InputNumber from 'primevue/inputnumber'
import Button from 'primevue/button'
import Tag from 'primevue/tag'

const route = useRoute()
const router = useRouter()
const confirm = useConfirm()
const toast = useToast()

const cycleCount = ref(null)
const lines = ref([])
const scanCode = ref('')
const selectedLine = ref(null)
const countedQuantity = ref(null)
const counting = ref(false)

const totalLines = computed(() => lines.value.length)
const countedLines = computed(() => lines.value.filter(l => l.status === 'counted').length)
const pendingLines = computed(() => lines.value.filter(l => l.status === 'pending').length)
const allLinesCounted = computed(() => pendingLines.value === 0 && totalLines.value > 0)

const difference = computed(() => {
  if (countedQuantity.value === null || !selectedLine.value) return 0
  return countedQuantity.value - selectedLine.value.expected_quantity
})

const differenceClass = computed(() => {
  if (difference.value === 0) return 'bg-green-100 text-green-800'
  if (difference.value > 0) return 'bg-blue-100 text-blue-800'
  return 'bg-red-100 text-red-800'
})

const differenceIcon = computed(() => {
  if (difference.value === 0) return 'pi pi-check-circle'
  if (difference.value > 0) return 'pi pi-arrow-up'
  return 'pi pi-arrow-down'
})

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

function getLineStatusLabel(status) {
  const labels = {
    pending: '대기',
    counted: '완료',
    adjusted: '조정완료'
  }
  return labels[status] || status
}

function getLineStatusSeverity(status) {
  const severities = {
    pending: 'warn',
    counted: 'success',
    adjusted: 'info'
  }
  return severities[status] || 'secondary'
}

function getDifferenceColor(diff) {
  if (diff === 0) return 'text-gray-600'
  if (diff > 0) return 'text-blue-600'
  return 'text-red-600'
}

function formatDate(date) {
  if (!date) return '-'
  return new Date(date).toLocaleDateString('ko-KR')
}

async function fetchCycleCount() {
  try {
    const response = await api.get(`/api/v1/cycle_counts/${route.params.id}`)
    cycleCount.value = response.data.data
    lines.value = cycleCount.value.cycle_count_lines || []
  } catch (error) {
    console.error('Failed to fetch cycle count:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '실사 정보를 불러올 수 없습니다.',
      life: 3000
    })
    goBack()
  }
}

async function handleItemScan() {
  if (!scanCode.value) return

  try {
    const itemResponse = await api.get('/api/v1/items', {
      params: {
        q: {
          barcode_or_item_code_eq: scanCode.value
        }
      }
    })

    const items = itemResponse.data.data
    if (items.length === 0) {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: '품목을 찾을 수 없습니다.',
        life: 3000
      })
      return
    }

    const item = items[0]

    // 실사 라인 찾기
    const line = lines.value.find(l => Number(l.inventory?.item_id) === Number(item.id))

    if (!line) {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: '이 품목은 실사 대상이 아닙니다.',
        life: 3000
      })
      return
    }

    selectLine(line)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: `품목: ${item.name}`,
      life: 2000
    })
  } catch (error) {
    console.error('Failed to scan item:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '품목 조회에 실패했습니다.',
      life: 3000
    })
  }
}

function selectLine(line) {
  selectedLine.value = line
  countedQuantity.value = line.counted_quantity !== null ? line.counted_quantity : line.expected_quantity
}

function cancelSelection() {
  selectedLine.value = null
  countedQuantity.value = null
  scanCode.value = ''
}

async function submitCount() {
  if (!selectedLine.value || countedQuantity.value === null) return

  counting.value = true

  try {
    const response = await api.post(`/api/v1/cycle_count_lines/${selectedLine.value.id}/count`, {
      counted_quantity: countedQuantity.value
    })

    const updatedLine = response.data.data

    // 라인 업데이트
    const index = lines.value.findIndex(l => l.id === updatedLine.id)
    if (index !== -1) {
      lines.value[index] = updatedLine
    }

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '실사가 완료되었습니다.',
      life: 2000
    })

    cancelSelection()
  } catch (error) {
    console.error('Failed to count:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '실사 처리에 실패했습니다.',
      life: 3000
    })
  } finally {
    counting.value = false
  }
}

function confirmComplete() {
  confirm.require({
    message: '실사를 완료하시겠습니까?',
    header: '실사 완료',
    icon: 'pi pi-exclamation-triangle',
    acceptLabel: '완료',
    rejectLabel: '취소',
    accept: () => completeCount()
  })
}

async function completeCount() {
  try {
    await api.post(`/api/v1/cycle_counts/${cycleCount.value.id}/complete`)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '실사가 완료되었습니다.',
      life: 3000
    })

    router.push({ name: 'cycle-count-detail', params: { id: cycleCount.value.id } })
  } catch (error) {
    console.error('Failed to complete cycle count:', error)

    const errorMessage = error.response?.data?.error || '실사 완료에 실패했습니다.'
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: errorMessage,
      life: 5000
    })
  }
}

function goBack() {
  router.push({ name: 'cycle-counts' })
}

onMounted(() => {
  fetchCycleCount()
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
