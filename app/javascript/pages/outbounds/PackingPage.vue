<template>
  <div class="packing-page">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">포장 작업</h1>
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
            <label class="text-sm text-gray-600">배송주소</label>
            <p class="font-semibold">{{ outbound.shipping_address || '-' }}</p>
          </div>
          <div>
            <label class="text-sm text-gray-600">상태</label>
            <Tag :severity="getStatusSeverity(outbound.status)">
              {{ getStatusLabel(outbound.status) }}
            </Tag>
          </div>
        </div>
      </div>

      <!-- 피킹 완료 품목 리스트 -->
      <div class="card mb-4">
        <h3 class="text-lg font-semibold mb-4">피킹 완료 품목</h3>
        <DataTable :value="outbound.outbound_lines" class="mb-4">
          <Column field="line_number" header="라인" style="width: 80px" />
          <Column field="item.item_code" header="품목코드" />
          <Column field="item.name" header="품목명" />
          <Column field="ordered_quantity" header="주문수량" />
          <Column field="picked_quantity" header="피킹수량">
            <template #body="{ data }">
              <span class="text-green-600 font-semibold">
                {{ data.picked_quantity || 0 }}
              </span>
            </template>
          </Column>
          <Column header="상태" style="width: 100px">
            <template #body="{ data }">
              <Tag v-if="data.picked_quantity >= data.ordered_quantity" severity="success">완료</Tag>
              <Tag v-else severity="warn">미완료</Tag>
            </template>
          </Column>
        </DataTable>

        <div class="flex justify-between items-center pt-4 border-t">
          <div>
            <p class="text-sm text-gray-600">총 품목: {{ outbound.outbound_lines?.length || 0 }}개</p>
            <p class="text-sm text-gray-600">총 수량: {{ totalQuantity }}</p>
          </div>
          <div class="flex gap-2">
            <Button
              label="송장 출력"
              icon="pi pi-print"
              severity="secondary"
              @click="printShippingLabel"
              :disabled="!canPack"
            />
            <Button
              label="포장 완료"
              icon="pi pi-check"
              @click="confirmPacking"
              :loading="submitting"
              :disabled="!canPack"
            />
          </div>
        </div>
      </div>

      <!-- 포장 정보 입력 -->
      <div class="card" v-if="outbound.status === 'picked'">
        <h3 class="text-lg font-semibold mb-4">포장 정보</h3>

        <div class="grid grid-cols-2 gap-4 mb-4">
          <div class="form-field">
            <label class="form-label">박스 수량</label>
            <InputNumber
              v-model="packForm.box_count"
              :min="1"
              :max="99"
              class="w-full"
              placeholder="박스 개수"
            />
          </div>
          <div class="form-field">
            <label class="form-label">총 중량 (kg)</label>
            <InputNumber
              v-model="packForm.total_weight"
              :min="0"
              :minFractionDigits="2"
              :maxFractionDigits="2"
              class="w-full"
              placeholder="중량"
            />
          </div>
        </div>

        <div class="form-field mb-4">
          <label class="form-label">송장번호</label>
          <InputText
            v-model="packForm.tracking_number"
            class="w-full"
            placeholder="송장번호 입력"
          />
        </div>

        <div class="form-field mb-4">
          <label class="form-label">포장 메모</label>
          <Textarea
            v-model="packForm.packing_notes"
            rows="3"
            class="w-full"
            placeholder="포장 시 특이사항"
          />
        </div>
      </div>

      <!-- 송장 출력 다이얼로그 -->
      <Dialog
        v-model:visible="printDialog"
        modal
        :closable="true"
        :style="{ width: '600px' }"
        header="송장 정보"
      >
        <div class="shipping-label">
          <div class="mb-4 p-4 border-2 border-dashed border-gray-300 rounded">
            <h4 class="font-bold text-lg mb-2">배송 정보</h4>
            <div class="grid grid-cols-2 gap-2 text-sm">
              <div>
                <span class="text-gray-600">출고번호:</span>
                <span class="font-semibold ml-2">{{ outbound.outbound_number }}</span>
              </div>
              <div>
                <span class="text-gray-600">송장번호:</span>
                <span class="font-semibold ml-2">{{ packForm.tracking_number || '-' }}</span>
              </div>
              <div>
                <span class="text-gray-600">고객:</span>
                <span class="font-semibold ml-2">{{ outbound.partner?.name }}</span>
              </div>
              <div>
                <span class="text-gray-600">연락처:</span>
                <span class="font-semibold ml-2">{{ outbound.partner?.phone || '-' }}</span>
              </div>
              <div class="col-span-2">
                <span class="text-gray-600">배송지:</span>
                <span class="font-semibold ml-2">{{ outbound.shipping_address || '-' }}</span>
              </div>
              <div>
                <span class="text-gray-600">박스 수:</span>
                <span class="font-semibold ml-2">{{ packForm.box_count || 1 }}박스</span>
              </div>
              <div>
                <span class="text-gray-600">총 중량:</span>
                <span class="font-semibold ml-2">{{ packForm.total_weight || 0 }}kg</span>
              </div>
            </div>
          </div>

          <div class="mb-4">
            <h4 class="font-bold text-sm mb-2">품목 목록</h4>
            <table class="w-full text-sm border">
              <thead class="bg-gray-50">
                <tr>
                  <th class="border px-2 py-1">품목코드</th>
                  <th class="border px-2 py-1">품목명</th>
                  <th class="border px-2 py-1">수량</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="line in outbound.outbound_lines" :key="line.id">
                  <td class="border px-2 py-1">{{ line.item?.item_code }}</td>
                  <td class="border px-2 py-1">{{ line.item?.name }}</td>
                  <td class="border px-2 py-1 text-right">{{ line.picked_quantity }}</td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>

        <template #footer>
          <Button label="닫기" severity="secondary" @click="printDialog = false" />
          <Button label="인쇄" icon="pi pi-print" @click="handlePrint" />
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
import DataTable from 'primevue/datatable'
import Column from 'primevue/column'
import Button from 'primevue/button'
import Tag from 'primevue/tag'
import InputNumber from 'primevue/inputnumber'
import InputText from 'primevue/inputtext'
import Textarea from 'primevue/textarea'
import Dialog from 'primevue/dialog'

const router = useRouter()
const route = useRoute()
const toast = useToast()

const outboundId = computed(() => route.params.id)
const outbound = ref(null)
const submitting = ref(false)
const printDialog = ref(false)

const packForm = ref({
  box_count: 1,
  total_weight: 0,
  tracking_number: '',
  packing_notes: ''
})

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

const totalQuantity = computed(() => {
  if (!outbound.value?.outbound_lines) return 0
  return outbound.value.outbound_lines.reduce(
    (sum, line) => sum + (line.picked_quantity || 0),
    0
  )
})

const canPack = computed(() => {
  if (!outbound.value) return false
  if (outbound.value.status !== 'picked') return false

  // 모든 라인이 피킹 완료되었는지 확인
  return outbound.value.outbound_lines.every(
    line => line.picked_quantity >= line.ordered_quantity
  )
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

function printShippingLabel() {
  printDialog.value = true
}

function handlePrint() {
  window.print()
  printDialog.value = false
}

async function confirmPacking() {
  submitting.value = true

  try {
    const payload = {
      box_count: packForm.value.box_count,
      total_weight: packForm.value.total_weight,
      tracking_number: packForm.value.tracking_number,
      packing_notes: packForm.value.packing_notes
    }

    await api.post(`/api/v1/outbounds/${outboundId.value}/pack`, payload)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '포장이 완료되었습니다.',
      life: 3000
    })

    // 출고 정보 새로고침
    await fetchOutbound()
  } catch (error) {
    console.error('Failed to pack:', error)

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
        detail: '포장 처리에 실패했습니다.',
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

.shipping-label {
  font-family: monospace;
}

@media print {
  .shipping-label {
    page-break-inside: avoid;
  }
}
</style>
