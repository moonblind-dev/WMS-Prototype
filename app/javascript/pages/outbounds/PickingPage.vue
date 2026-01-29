<template>
  <div class="picking-page">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">피킹 작업</h1>
      <Button
        label="목록으로"
        icon="pi pi-list"
        severity="secondary"
        @click="goToList"
      />
    </div>

    <div v-if="!outbound" class="card">
      <div class="text-center py-8">
        <i class="pi pi-spin pi-spinner text-4xl text-gray-400"></i>
        <p class="text-gray-500 mt-4">출고 정보를 불러오는 중...</p>
      </div>
    </div>

    <div v-else>
      <!-- 출고 정보 -->
      <div class="card mb-4">
        <div class="grid grid-cols-2 gap-4">
          <div>
            <label class="text-sm text-gray-600">출고번호</label>
            <p class="font-semibold text-lg">{{ outbound.outbound_number }}</p>
          </div>
          <div>
            <label class="text-sm text-gray-600">고객</label>
            <p class="font-semibold">{{ outbound.partner?.name }}</p>
          </div>
          <div>
            <label class="text-sm text-gray-600">상태</label>
            <Tag :severity="getStatusSeverity(outbound.status)">
              {{ getStatusLabel(outbound.status) }}
            </Tag>
          </div>
          <div>
            <label class="text-sm text-gray-600">진행률</label>
            <ProgressBar :value="progressPercentage" />
          </div>
        </div>
      </div>

      <!-- 피킹 리스트 -->
      <div class="card mb-4">
        <h3 class="text-lg font-semibold mb-4">피킹 리스트</h3>
        <DataTable :value="outbound.outbound_lines" class="mb-4">
          <Column field="line_number" header="라인" style="width: 80px" />
          <Column field="item.item_code" header="품목코드" />
          <Column field="item.name" header="품목명" />
          <Column field="location.location_code" header="로케이션">
            <template #body="{ data }">
              <span class="font-mono font-semibold">{{ data.location?.location_code }}</span>
            </template>
          </Column>
          <Column field="ordered_quantity" header="지시수량" />
          <Column field="picked_quantity" header="피킹수량">
            <template #body="{ data }">
              <span :class="{ 'text-green-600 font-semibold': data.picked_quantity >= data.ordered_quantity }">
                {{ data.picked_quantity || 0 }}
              </span>
            </template>
          </Column>
          <Column header="상태" style="width: 100px">
            <template #body="{ data }">
              <Tag v-if="data.picked_quantity >= data.ordered_quantity" severity="success">완료</Tag>
              <Tag v-else-if="data.picked_quantity > 0" severity="warn">진행중</Tag>
              <Tag v-else severity="secondary">대기</Tag>
            </template>
          </Column>
          <Column header="액션" style="width: 100px">
            <template #body="{ data }">
              <Button
                v-if="data.picked_quantity < data.ordered_quantity"
                label="피킹"
                size="small"
                @click="startPicking(data)"
              />
            </template>
          </Column>
        </DataTable>
      </div>

      <!-- 피킹 다이얼로그 -->
      <Dialog
        v-model:visible="pickingDialog"
        modal
        :closable="false"
        :style="{ width: '600px' }"
      >
        <template #header>
          <h3 class="text-xl font-bold">피킹 스캔</h3>
        </template>

        <div v-if="currentLine">
          <div class="mb-4 p-4 bg-blue-50 rounded">
            <div class="grid grid-cols-2 gap-2 text-sm">
              <div>
                <span class="text-gray-600">품목:</span>
                <span class="font-semibold ml-2">{{ currentLine.item?.name }}</span>
              </div>
              <div>
                <span class="text-gray-600">로케이션:</span>
                <span class="font-mono font-semibold ml-2">{{ currentLine.location?.location_code }}</span>
              </div>
              <div>
                <span class="text-gray-600">지시수량:</span>
                <span class="font-semibold ml-2">{{ currentLine.ordered_quantity }}</span>
              </div>
              <div>
                <span class="text-gray-600">남은수량:</span>
                <span class="font-semibold ml-2 text-blue-600">
                  {{ currentLine.ordered_quantity - (currentLine.picked_quantity || 0) }}
                </span>
              </div>
            </div>
          </div>

          <div class="form-field mb-4">
            <label class="form-label required">로케이션 바코드</label>
            <BarcodeInput
              v-model="pickForm.location_barcode"
              :class="{ 'p-invalid': pickErrors.location }"
              placeholder="로케이션 스캔"
              autofocus
              @scan="handleLocationScan"
            />
            <small v-if="pickErrors.location" class="p-error">{{ pickErrors.location }}</small>
          </div>

          <div class="form-field mb-4">
            <label class="form-label required">품목 바코드</label>
            <BarcodeInput
              v-model="pickForm.item_barcode"
              :class="{ 'p-invalid': pickErrors.item }"
              :disabled="!pickForm.location_id"
              placeholder="품목 스캔"
              @scan="handleItemScan"
            />
            <small v-if="pickErrors.item" class="p-error">{{ pickErrors.item }}</small>
          </div>

          <div class="form-field mb-4">
            <label class="form-label required">피킹 수량</label>
            <InputNumber
              v-model="pickForm.quantity"
              :class="{ 'p-invalid': pickErrors.quantity }"
              :disabled="!pickForm.item_id"
              :min="1"
              :max="currentLine.ordered_quantity - (currentLine.picked_quantity || 0)"
              class="w-full"
            />
            <small v-if="pickErrors.quantity" class="p-error">{{ pickErrors.quantity }}</small>
          </div>
        </div>

        <template #footer>
          <Button
            label="취소"
            severity="secondary"
            @click="cancelPicking"
          />
          <Button
            label="확인"
            @click="confirmPicking"
            :loading="submitting"
            :disabled="!canConfirm"
          />
        </template>
      </Dialog>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import BarcodeInput from '@/components/common/BarcodeInput.vue'
import DataTable from 'primevue/datatable'
import Column from 'primevue/column'
import Button from 'primevue/button'
import Tag from 'primevue/tag'
import ProgressBar from 'primevue/progressbar'
import Dialog from 'primevue/dialog'
import InputNumber from 'primevue/inputnumber'

const router = useRouter()
const route = useRoute()
const toast = useToast()

const outboundId = computed(() => route.params.id)
const outbound = ref(null)
const pickingDialog = ref(false)
const currentLine = ref(null)
const submitting = ref(false)

const pickForm = ref({
  location_barcode: '',
  location_id: null,
  item_barcode: '',
  item_id: null,
  quantity: 1
})

const pickErrors = ref({})

const statusLabels = {
  received: '접수',
  allocated: '할당완료',
  picking: '피킹중',
  picked: '피킹완료',
  packing: '포장중',
  packed: '포장완료',
  shipped: '출하완료',
  cancelled: '취소'
}

const progressPercentage = computed(() => {
  if (!outbound.value?.outbound_lines) return 0
  const lines = outbound.value.outbound_lines
  const totalOrdered = lines.reduce((sum, line) => sum + line.ordered_quantity, 0)
  const totalPicked = lines.reduce((sum, line) => sum + (line.picked_quantity || 0), 0)
  return totalOrdered > 0 ? Math.round((totalPicked / totalOrdered) * 100) : 0
})

const canConfirm = computed(() => {
  return pickForm.value.location_id &&
         pickForm.value.item_id &&
         pickForm.value.quantity > 0
})

function getStatusLabel(status) {
  return statusLabels[status] || status
}

function getStatusSeverity(status) {
  const severities = {
    received: 'secondary',
    allocated: 'info',
    picking: 'warn',
    picked: 'success',
    packing: 'warn',
    packed: 'success',
    shipped: 'success',
    cancelled: 'danger'
  }
  return severities[status] || 'secondary'
}

function startPicking(line) {
  currentLine.value = line
  pickForm.value = {
    location_barcode: '',
    location_id: null,
    item_barcode: '',
    item_id: null,
    quantity: line.ordered_quantity - (line.picked_quantity || 0)
  }
  pickErrors.value = {}
  pickingDialog.value = true
}

function cancelPicking() {
  pickingDialog.value = false
  currentLine.value = null
  pickForm.value = {
    location_barcode: '',
    location_id: null,
    item_barcode: '',
    item_id: null,
    quantity: 1
  }
  pickErrors.value = {}
}

async function handleLocationScan() {
  pickErrors.value.location = null

  try {
    const searchValue = pickForm.value.location_barcode.trim()
    console.log('Scanning location:', searchValue)

    // 바코드 또는 로케이션 코드로 조회
    const response = await api.get('/api/v1/locations', {
      params: {
        q: {
          barcode_or_location_code_eq: searchValue
        }
      }
    })

    console.log('Location API response:', response.data)
    console.log('Expected location_id:', currentLine.value.location_id)

    if (response.data.data && response.data.data.length > 0) {
      const location = response.data.data[0]
      console.log('Found location:', location)

      // 현재 라인의 로케이션과 일치하는지 확인 (타입 변환 후 비교)
      if (Number(location.id) === Number(currentLine.value.location_id)) {
        pickForm.value.location_id = location.id
        console.log('Location matched, set location_id:', pickForm.value.location_id)
        toast.add({
          severity: 'success',
          summary: '확인',
          detail: `로케이션: ${location.location_code}`,
          life: 2000
        })
      } else {
        console.log('Location mismatch:', location.id, 'vs', currentLine.value.location_id)
        pickErrors.value.location = `로케이션이 일치하지 않습니다. (입력: ${location.location_code}, 예상: ${currentLine.value.location?.location_code})`
        pickForm.value.location_id = null
      }
    } else {
      console.log('No location found')
      pickErrors.value.location = `로케이션을 찾을 수 없습니다. (입력값: ${searchValue})`
      pickForm.value.location_id = null
    }
  } catch (error) {
    console.error('Failed to scan location:', error)
    pickErrors.value.location = '로케이션 조회 실패'
  }
}

async function handleItemScan() {
  pickErrors.value.item = null

  try {
    const searchValue = pickForm.value.item_barcode.trim()
    console.log('Scanning item:', searchValue)

    // 바코드 또는 품목 코드로 조회
    const response = await api.get('/api/v1/items', {
      params: {
        q: {
          barcode_or_item_code_eq: searchValue
        }
      }
    })

    console.log('Item API response:', response.data)
    console.log('Expected item_id:', currentLine.value.item_id)

    if (response.data.data && response.data.data.length > 0) {
      const item = response.data.data[0]
      console.log('Found item:', item)

      // 현재 라인의 품목과 일치하는지 확인 (타입 변환 후 비교)
      if (Number(item.id) === Number(currentLine.value.item_id)) {
        pickForm.value.item_id = item.id
        console.log('Item matched, set item_id:', pickForm.value.item_id)
        console.log('canConfirm check:', {
          location_id: pickForm.value.location_id,
          item_id: pickForm.value.item_id,
          quantity: pickForm.value.quantity
        })
        toast.add({
          severity: 'success',
          summary: '확인',
          detail: `품목: ${item.name}`,
          life: 2000
        })
      } else {
        console.log('Item mismatch:', item.id, 'vs', currentLine.value.item_id)
        pickErrors.value.item = `품목이 일치하지 않습니다. (입력: ${item.name}, 예상: ${currentLine.value.item?.name})`
        pickForm.value.item_id = null
      }
    } else {
      console.log('No item found')
      pickErrors.value.item = `품목을 찾을 수 없습니다. (입력값: ${searchValue})`
      pickForm.value.item_id = null
    }
  } catch (error) {
    console.error('Failed to scan item:', error)
    pickErrors.value.item = '품목 조회 실패'
  }
}

async function confirmPicking() {
  pickErrors.value = {}
  submitting.value = true

  try {
    const payload = {
      line_id: currentLine.value.id,
      location_id: pickForm.value.location_id,
      item_id: pickForm.value.item_id,
      quantity: pickForm.value.quantity
    }

    await api.post(`/api/v1/outbounds/${outboundId.value}/pick`, payload)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '피킹이 완료되었습니다.',
      life: 3000
    })

    // 출고 정보 새로고침
    await fetchOutbound()
    cancelPicking()
  } catch (error) {
    console.error('Failed to pick:', error)

    if (error.response?.data?.error) {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: error.response.data.error,
        life: 5000
      })
    } else {
      toast.add({
        severity: 'error',
        summary: '오류',
        detail: '피킹 처리에 실패했습니다.',
        life: 3000
      })
    }
  } finally {
    submitting.value = false
  }
}

async function fetchOutbound() {
  try {
    const response = await api.get(`/api/v1/outbounds/${outboundId.value}`)
    outbound.value = response.data.data
  } catch (error) {
    console.error('Failed to fetch outbound:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '출고 정보를 불러올 수 없습니다.',
      life: 3000
    })
  }
}

function goToList() {
  router.push({ name: 'outbounds' })
}

onMounted(() => {
  fetchOutbound()
})
</script>

<style scoped>
.form-label.required::after {
  content: ' *';
  color: #ef4444;
}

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
