<template>
  <div class="return-receive-page">
    <div class="page-header">
      <h1>반품 입고</h1>
      <Button label="상세" icon="pi pi-info-circle" class="p-button-secondary" @click="goToDetail" />
    </div>

    <Card class="info-card">
      <template #content>
        <div class="info-grid">
          <div class="info-item">
            <label>반품번호</label>
            <span>{{ returnData.return_number }}</span>
          </div>
          <div class="info-item">
            <label>거래처</label>
            <span>{{ returnData.partner_name }}</span>
          </div>
          <div class="info-item">
            <label>반품일자</label>
            <span>{{ returnData.return_date }}</span>
          </div>
          <div class="info-item">
            <label>반품사유</label>
            <span>{{ returnData.return_reason || '-' }}</span>
          </div>
        </div>
      </template>
    </Card>

    <Card class="scan-card">
      <template #title>입고 진행</template>
      <template #content>
        <BarcodeInput
          v-model="scannedBarcode"
          label="품목 바코드 스캔"
          placeholder="바코드를 스캔하세요"
          @scan="handleBarcodeScanned"
        />

        <div v-if="selectedLine" class="selected-item">
          <h3>{{ selectedLine.item_name }} ({{ selectedLine.item_code }})</h3>
          <div class="quantity-input">
            <label>입고 수량</label>
            <InputNumber
              v-model="receivedQuantity"
              :min="1"
              showButtons
              buttonLayout="horizontal"
              incrementButtonIcon="pi pi-plus"
              decrementButtonIcon="pi pi-minus"
            />
            <span class="expected">/ 예상: {{ selectedLine.expected_quantity }}</span>
          </div>
          <div class="condition-input">
            <label>상태</label>
            <div class="condition-buttons">
              <Button
                label="양호"
                :class="{ 'p-button-success': selectedCondition === 'good' }"
                @click="selectedCondition = 'good'"
              />
              <Button
                label="파손"
                :class="{ 'p-button-warning': selectedCondition === 'damaged' }"
                @click="selectedCondition = 'damaged'"
              />
              <Button
                label="불량"
                :class="{ 'p-button-danger': selectedCondition === 'defective' }"
                @click="selectedCondition = 'defective'"
              />
            </div>
          </div>
          <Button label="입고 확인" icon="pi pi-check" class="p-button-success" @click="confirmReceive" />
        </div>

        <div class="progress-info">
          <p>진행 상황: {{ completedLines }} / {{ totalLines }} 품목 입고 완료</p>
          <ProgressBar :value="progressPercent" />
        </div>
      </template>
    </Card>

    <Card class="lines-card">
      <template #title>반품 품목 목록</template>
      <template #content>
        <DataTable :value="returnLines" stripedRows>
          <Column field="item_code" header="품목코드" />
          <Column field="item_name" header="품목명" />
          <Column field="expected_quantity" header="예상수량" />
          <Column field="received_quantity" header="입고수량">
            <template #body="{ data }">
              <span :class="{ 'text-success': data.received_quantity > 0 }">
                {{ data.received_quantity || 0 }}
              </span>
            </template>
          </Column>
          <Column field="condition" header="상태">
            <template #body="{ data }">
              <Tag v-if="data.condition !== 'pending'" :value="getConditionLabel(data.condition)" :severity="getConditionSeverity(data.condition)" />
              <span v-else>-</span>
            </template>
          </Column>
          <Column header="상태">
            <template #body="{ data }">
              <Tag v-if="data.received_quantity > 0" value="완료" severity="success" />
              <Tag v-else value="대기" severity="warning" />
            </template>
          </Column>
        </DataTable>
      </template>
    </Card>

    <div class="action-buttons">
      <Button
        v-if="returnData.status === 'registered'"
        label="입고 완료"
        icon="pi pi-check"
        class="p-button-success p-button-lg"
        @click="completeReceive"
        :disabled="completedLines === 0"
      />
      <div v-else class="info-message">
        <i class="pi pi-info-circle"></i>
        <span>이 반품은 이미 입고 완료되었습니다.</span>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import axios from 'axios'
import Card from 'primevue/card'
import Button from 'primevue/button'
import InputNumber from 'primevue/inputnumber'
import DataTable from 'primevue/datatable'
import Column from 'primevue/column'
import Tag from 'primevue/tag'
import ProgressBar from 'primevue/progressbar'
import BarcodeInput from '@/components/common/BarcodeInput.vue'

const router = useRouter()
const route = useRoute()
const toast = useToast()

const returnData = ref({})
const returnLines = ref([])
const scannedBarcode = ref('')
const selectedLine = ref(null)
const receivedQuantity = ref(1)
const selectedCondition = ref('good')

const totalLines = computed(() => returnLines.value.length)
const completedLines = computed(() => returnLines.value.filter(line => line.received_quantity > 0).length)
const progressPercent = computed(() => totalLines.value > 0 ? (completedLines.value / totalLines.value) * 100 : 0)

const loadReturn = async () => {
  try {
    const response = await axios.get(`/api/v1/returns/${route.params.id}`)
    returnData.value = response.data.data
    returnLines.value = response.data.data.return_lines
  } catch (error) {
    console.error('Error loading return:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '반품 정보를 불러오는데 실패했습니다.',
      life: 3000
    })
  }
}

const handleBarcodeScanned = (barcode) => {
  if (!barcode) return

  const line = returnLines.value.find(l => l.item_code === barcode || l.item_barcode === barcode)
  if (line) {
    selectedLine.value = line
    receivedQuantity.value = line.expected_quantity
    selectedCondition.value = 'good'
    scannedBarcode.value = ''
    toast.add({
      severity: 'success',
      summary: '품목 선택',
      detail: `${line.item_name}이(가) 선택되었습니다.`,
      life: 2000
    })
  } else {
    toast.add({
      severity: 'warn',
      summary: '품목 없음',
      detail: '반품 목록에 없는 품목입니다.',
      life: 3000
    })
  }
}

const confirmReceive = async () => {
  if (!selectedLine.value) return

  if (!selectedCondition.value) {
    toast.add({
      severity: 'warn',
      summary: '입력 필요',
      detail: '상태를 선택해주세요.',
      life: 3000
    })
    return
  }

  try {
    await axios.post(`/api/v1/return_lines/${selectedLine.value.id}/receive`, {
      received_quantity: receivedQuantity.value,
      condition: selectedCondition.value
    })

    toast.add({
      severity: 'success',
      summary: '입고 완료',
      detail: `${selectedLine.value.item_name} 입고가 완료되었습니다.`,
      life: 2000
    })

    selectedLine.value = null
    receivedQuantity.value = 1
    selectedCondition.value = 'good'
    loadReturn()
  } catch (error) {
    console.error('Error receiving item:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '입고 처리에 실패했습니다.',
      life: 3000
    })
  }
}

const completeReceive = async () => {
  if (completedLines.value === 0) {
    toast.add({
      severity: 'warn',
      summary: '입고 필요',
      detail: '최소 1개 이상의 품목을 입고해야 합니다.',
      life: 3000
    })
    return
  }

  if (!confirm('입고를 완료하시겠습니까?')) return

  try {
    await axios.post(`/api/v1/returns/${route.params.id}/receive`)
    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '입고가 완료되었습니다.',
      life: 3000
    })
    router.push({ name: 'return-detail', params: { id: route.params.id } })
  } catch (error) {
    console.error('Error completing receive:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '입고 완료 처리에 실패했습니다.',
      life: 3000
    })
  }
}

const getConditionLabel = (condition) => {
  const labels = {
    good: '양호',
    damaged: '파손',
    defective: '불량'
  }
  return labels[condition] || condition
}

const getConditionSeverity = (condition) => {
  const severities = {
    good: 'success',
    damaged: 'warning',
    defective: 'danger'
  }
  return severities[condition] || 'info'
}

const goToDetail = () => {
  router.push({ name: 'return-detail', params: { id: route.params.id } })
}

onMounted(() => {
  loadReturn()
})
</script>

<style scoped>
.return-receive-page {
  padding: 1.5rem;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 1.5rem;
}

.page-header h1 {
  margin: 0;
  font-size: 1.75rem;
  font-weight: 600;
}

.info-card,
.scan-card,
.lines-card {
  margin-bottom: 1.5rem;
}

.info-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 1.5rem;
}

.info-item {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
}

.info-item label {
  font-size: 0.75rem;
  color: #94a3b8;
  font-weight: 500;
}

.info-item span {
  font-size: 1rem;
  color: #1e293b;
  font-weight: 500;
}

.selected-item {
  margin-top: 1.5rem;
  padding: 1.5rem;
  background: #f8fafc;
  border-radius: 8px;
}

.selected-item h3 {
  margin: 0 0 1rem 0;
  color: #1e40af;
}

.quantity-input,
.condition-input {
  margin-bottom: 1rem;
}

.quantity-input {
  display: flex;
  align-items: center;
  gap: 1rem;
}

.quantity-input label,
.condition-input label {
  font-size: 0.875rem;
  font-weight: 500;
  color: #475569;
  min-width: 80px;
}

.quantity-input .expected {
  color: #64748b;
  font-size: 0.875rem;
}

.condition-buttons {
  display: flex;
  gap: 0.5rem;
}

.progress-info {
  margin-top: 1.5rem;
  padding-top: 1.5rem;
  border-top: 1px solid #e2e8f0;
}

.progress-info p {
  margin: 0 0 0.5rem 0;
  font-size: 0.875rem;
  font-weight: 500;
  color: #475569;
}

.text-success {
  color: #10b981;
  font-weight: 600;
}

.action-buttons {
  display: flex;
  justify-content: center;
  gap: 1rem;
  margin-top: 2rem;
}

.info-message {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  padding: 1rem;
  background: #e0f2fe;
  color: #0369a1;
  border-radius: 6px;
  font-size: 1rem;
}

.info-message i {
  font-size: 1.25rem;
}
</style>
