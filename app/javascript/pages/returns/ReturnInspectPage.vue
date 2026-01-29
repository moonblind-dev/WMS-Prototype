<template>
  <div class="return-inspect-page">
    <div class="page-header">
      <h1>반품 검수</h1>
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
            <label>입고일시</label>
            <span>{{ formatDateTime(returnData.received_at) }}</span>
          </div>
        </div>
      </template>
    </Card>

    <Card class="scan-card">
      <template #title>검수 진행</template>
      <template #content>
        <BarcodeInput
          v-model="scannedBarcode"
          label="품목 바코드 스캔"
          placeholder="바코드를 스캔하세요"
          @scan="handleBarcodeScanned"
        />

        <div v-if="selectedLine" class="selected-item">
          <h3>{{ selectedLine.item_name }} ({{ selectedLine.item_code }})</h3>
          <div class="item-info">
            <span><strong>입고수량:</strong> {{ selectedLine.received_quantity }}</span>
            <span><strong>입고상태:</strong> {{ getConditionLabel(selectedLine.condition) }}</span>
          </div>

          <div class="disposition-input">
            <label>처리 방법 *</label>
            <div class="disposition-buttons">
              <Button
                label="재입고"
                icon="pi pi-box"
                :class="{ 'p-button-success': selectedDisposition === 'restock' }"
                @click="selectedDisposition = 'restock'"
              />
              <Button
                label="폐기"
                icon="pi pi-trash"
                :class="{ 'p-button-danger': selectedDisposition === 'scrap' }"
                @click="selectedDisposition = 'scrap'"
              />
              <Button
                label="공급사 반송"
                icon="pi pi-replay"
                :class="{ 'p-button-warning': selectedDisposition === 'return_to_vendor' }"
                @click="selectedDisposition = 'return_to_vendor'"
              />
            </div>
          </div>

          <div class="notes-input">
            <label>검수 메모</label>
            <Textarea v-model="inspectionNotes" rows="3" placeholder="검수 내용을 입력하세요 (선택사항)" />
          </div>

          <Button label="검수 완료" icon="pi pi-check" class="p-button-success" @click="confirmInspection" />
        </div>

        <div class="progress-info">
          <p>진행 상황: {{ completedLines }} / {{ totalLines }} 품목 검수 완료</p>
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
          <Column field="received_quantity" header="입고수량" />
          <Column field="condition" header="입고상태">
            <template #body="{ data }">
              <Tag :value="getConditionLabel(data.condition)" :severity="getConditionSeverity(data.condition)" />
            </template>
          </Column>
          <Column field="disposition" header="처리방법">
            <template #body="{ data }">
              <Tag v-if="data.disposition" :value="getDispositionLabel(data.disposition)" :severity="getDispositionSeverity(data.disposition)" />
              <span v-else>-</span>
            </template>
          </Column>
          <Column field="notes" header="메모">
            <template #body="{ data }">
              {{ data.notes || '-' }}
            </template>
          </Column>
          <Column header="상태">
            <template #body="{ data }">
              <Tag v-if="data.disposition" value="완료" severity="success" />
              <Tag v-else value="대기" severity="warning" />
            </template>
          </Column>
        </DataTable>
      </template>
    </Card>

    <div class="action-buttons">
      <Button label="검수 완료" icon="pi pi-check" class="p-button-success p-button-lg" @click="completeInspection" :disabled="completedLines === 0" />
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
import Textarea from 'primevue/textarea'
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
const selectedDisposition = ref(null)
const inspectionNotes = ref('')

const totalLines = computed(() => returnLines.value.length)
const completedLines = computed(() => returnLines.value.filter(line => line.disposition).length)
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
    selectedDisposition.value = line.disposition || (line.condition === 'good' ? 'restock' : 'scrap')
    inspectionNotes.value = line.notes || ''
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

const confirmInspection = async () => {
  if (!selectedLine.value) return

  if (!selectedDisposition.value) {
    toast.add({
      severity: 'warn',
      summary: '입력 필요',
      detail: '처리 방법을 선택해주세요.',
      life: 3000
    })
    return
  }

  try {
    await axios.post(`/api/v1/return_lines/${selectedLine.value.id}/inspect_line`, {
      disposition: selectedDisposition.value,
      notes: inspectionNotes.value
    })

    toast.add({
      severity: 'success',
      summary: '검수 완료',
      detail: `${selectedLine.value.item_name} 검수가 완료되었습니다.`,
      life: 2000
    })

    selectedLine.value = null
    selectedDisposition.value = null
    inspectionNotes.value = ''
    loadReturn()
  } catch (error) {
    console.error('Error inspecting item:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '검수 처리에 실패했습니다.',
      life: 3000
    })
  }
}

const completeInspection = async () => {
  if (completedLines.value === 0) {
    toast.add({
      severity: 'warn',
      summary: '검수 필요',
      detail: '최소 1개 이상의 품목을 검수해야 합니다.',
      life: 3000
    })
    return
  }

  if (!confirm('검수를 완료하시겠습니까?')) return

  try {
    await axios.post(`/api/v1/returns/${route.params.id}/inspect`)
    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '검수가 완료되었습니다.',
      life: 3000
    })
    router.push({ name: 'return-detail', params: { id: route.params.id } })
  } catch (error) {
    console.error('Error completing inspection:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '검수 완료 처리에 실패했습니다.',
      life: 3000
    })
  }
}

const formatDateTime = (datetime) => {
  if (!datetime) return '-'
  return new Date(datetime).toLocaleString('ko-KR')
}

const getConditionLabel = (condition) => {
  const labels = {
    good: '양호',
    damaged: '파손',
    defective: '불량',
    pending: '대기'
  }
  return labels[condition] || condition
}

const getConditionSeverity = (condition) => {
  const severities = {
    good: 'success',
    damaged: 'warning',
    defective: 'danger',
    pending: 'info'
  }
  return severities[condition] || 'info'
}

const getDispositionLabel = (disposition) => {
  const labels = {
    restock: '재입고',
    scrap: '폐기',
    return_to_vendor: '공급사 반송'
  }
  return labels[disposition] || disposition
}

const getDispositionSeverity = (disposition) => {
  const severities = {
    restock: 'success',
    scrap: 'danger',
    return_to_vendor: 'warning'
  }
  return severities[disposition] || 'info'
}

const goToDetail = () => {
  router.push({ name: 'return-detail', params: { id: route.params.id } })
}

onMounted(() => {
  loadReturn()
})
</script>

<style scoped>
.return-inspect-page {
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

.item-info {
  display: flex;
  gap: 2rem;
  margin-bottom: 1.5rem;
  padding: 1rem;
  background: white;
  border-radius: 6px;
}

.disposition-input,
.notes-input {
  margin-bottom: 1rem;
}

.disposition-input label,
.notes-input label {
  display: block;
  font-size: 0.875rem;
  font-weight: 500;
  color: #475569;
  margin-bottom: 0.5rem;
}

.disposition-buttons {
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

.action-buttons {
  display: flex;
  justify-content: center;
  gap: 1rem;
  margin-top: 2rem;
}
</style>
