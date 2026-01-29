<template>
  <div class="return-create-page">
    <div class="page-header">
      <h1>반품 등록</h1>
      <Button label="목록" icon="pi pi-list" class="p-button-secondary" @click="goToList" />
    </div>

    <div class="wizard-container">
      <Steps :model="steps" :activeIndex="activeStep" />

      <!-- Step 1: 반품 기본 정보 -->
      <Card v-if="activeStep === 0" class="step-card">
        <template #title>반품 기본 정보</template>
        <template #content>
          <div class="form-grid">
            <div class="form-item">
              <label>거래처 *</label>
              <Dropdown
                v-model="returnData.partner_id"
                :options="partners"
                optionLabel="name"
                optionValue="id"
                placeholder="거래처 선택"
                filter
                showClear
              />
            </div>

            <div class="form-item">
              <label>반품일자 *</label>
              <Calendar v-model="returnData.return_date" dateFormat="yy-mm-dd" showButtonBar />
            </div>

            <div class="form-item">
              <label>원출고번호</label>
              <Dropdown
                v-model="returnData.original_outbound_id"
                :options="outbounds"
                optionLabel="outbound_number"
                optionValue="id"
                placeholder="원출고번호 선택 (선택사항)"
                filter
                showClear
              />
            </div>

            <div class="form-item">
              <label>반품사유</label>
              <InputText v-model="returnData.return_reason" placeholder="반품사유 입력" />
            </div>

            <div class="form-item full-width">
              <label>비고</label>
              <Textarea v-model="returnData.notes" rows="3" placeholder="비고 입력" />
            </div>
          </div>

          <div class="step-actions">
            <Button label="다음" icon="pi pi-arrow-right" iconPos="right" @click="nextStep" />
          </div>
        </template>
      </Card>

      <!-- Step 2: 반품 품목 -->
      <Card v-if="activeStep === 1" class="step-card">
        <template #title>반품 품목</template>
        <template #content>
          <div class="add-item-section">
            <BarcodeInput
              v-model="scannedBarcode"
              label="품목 바코드"
              placeholder="바코드를 스캔하거나 입력하세요"
              @scan="handleBarcodeScanned"
            />
          </div>

          <DataTable :value="returnLines" stripedRows>
            <Column field="item_code" header="품목코드" />
            <Column field="item_name" header="품목명" />
            <Column field="expected_quantity" header="반품수량">
              <template #body="{ data, index }">
                <InputNumber
                  v-model="returnLines[index].expected_quantity"
                  :min="1"
                  showButtons
                  buttonLayout="horizontal"
                  incrementButtonIcon="pi pi-plus"
                  decrementButtonIcon="pi pi-minus"
                />
              </template>
            </Column>
            <Column field="lot_number" header="LOT번호">
              <template #body="{ data, index }">
                <InputText v-model="returnLines[index].lot_number" placeholder="LOT번호 입력" />
              </template>
            </Column>
            <Column header="작업">
              <template #body="{ index }">
                <Button icon="pi pi-trash" class="p-button-danger p-button-sm" @click="removeItem(index)" />
              </template>
            </Column>
          </DataTable>

          <div class="step-actions">
            <Button label="이전" icon="pi pi-arrow-left" class="p-button-secondary" @click="previousStep" />
            <Button label="등록" icon="pi pi-check" class="p-button-success" @click="createReturn" :disabled="returnLines.length === 0" />
          </div>
        </template>
      </Card>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import axios from 'axios'
import Card from 'primevue/card'
import Button from 'primevue/button'
import InputText from 'primevue/inputtext'
import Textarea from 'primevue/textarea'
import Calendar from 'primevue/calendar'
import Dropdown from 'primevue/dropdown'
import DataTable from 'primevue/datatable'
import Column from 'primevue/column'
import InputNumber from 'primevue/inputnumber'
import Steps from 'primevue/steps'
import BarcodeInput from '@/components/common/BarcodeInput.vue'

const router = useRouter()
const toast = useToast()

const activeStep = ref(0)
const steps = [
  { label: '기본 정보' },
  { label: '반품 품목' }
]

const returnData = ref({
  partner_id: null,
  return_date: new Date(),
  original_outbound_id: null,
  return_reason: '',
  notes: ''
})

const returnLines = ref([])
const scannedBarcode = ref('')
const partners = ref([])
const outbounds = ref([])

const loadPartners = async () => {
  try {
    const response = await axios.get('/api/v1/partners', {
      params: { per_page: 1000 }
    })
    partners.value = response.data.data
  } catch (error) {
    console.error('Error loading partners:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '거래처 목록을 불러오는데 실패했습니다.',
      life: 3000
    })
  }
}

const loadOutbounds = async () => {
  try {
    const response = await axios.get('/api/v1/outbounds', {
      params: {
        per_page: 1000,
        q: { status_eq: 'shipped' }
      }
    })
    outbounds.value = response.data.data
  } catch (error) {
    console.error('Error loading outbounds:', error)
  }
}

const handleBarcodeScanned = async (barcode) => {
  if (!barcode) return

  try {
    // Search by both item_code and barcode
    const response = await axios.get('/api/v1/items', {
      params: {
        q: {
          item_code_or_barcode_eq: barcode
        }
      }
    })

    if (response.data.data && response.data.data.length > 0) {
      const item = response.data.data[0]

      // Check if item already exists
      const existingIndex = returnLines.value.findIndex(line => line.item_id === item.id)
      if (existingIndex >= 0) {
        returnLines.value[existingIndex].expected_quantity += 1
        toast.add({
          severity: 'info',
          summary: '수량 증가',
          detail: `${item.name} 수량이 증가했습니다.`,
          life: 2000
        })
      } else {
        returnLines.value.push({
          item_id: item.id,
          item_code: item.item_code,
          item_name: item.name,
          expected_quantity: 1,
          lot_number: ''
        })
        toast.add({
          severity: 'success',
          summary: '품목 추가',
          detail: `${item.name}이(가) 추가되었습니다.`,
          life: 2000
        })
      }
      scannedBarcode.value = ''
    } else {
      toast.add({
        severity: 'warn',
        summary: '품목 없음',
        detail: '해당 바코드의 품목을 찾을 수 없습니다.',
        life: 3000
      })
    }
  } catch (error) {
    console.error('Error finding item:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '품목 조회에 실패했습니다.',
      life: 3000
    })
  }
}

const removeItem = (index) => {
  returnLines.value.splice(index, 1)
}

const nextStep = () => {
  if (!returnData.value.partner_id) {
    toast.add({
      severity: 'warn',
      summary: '입력 필요',
      detail: '거래처를 선택해주세요.',
      life: 3000
    })
    return
  }

  if (!returnData.value.return_date) {
    toast.add({
      severity: 'warn',
      summary: '입력 필요',
      detail: '반품일자를 선택해주세요.',
      life: 3000
    })
    return
  }

  activeStep.value = 1
}

const previousStep = () => {
  activeStep.value = 0
}

const createReturn = async () => {
  if (returnLines.value.length === 0) {
    toast.add({
      severity: 'warn',
      summary: '입력 필요',
      detail: '반품 품목을 추가해주세요.',
      life: 3000
    })
    return
  }

  try {
    const payload = {
      return: {
        partner_id: returnData.value.partner_id,
        return_date: returnData.value.return_date.toISOString().split('T')[0],
        original_outbound_id: returnData.value.original_outbound_id,
        return_reason: returnData.value.return_reason,
        notes: returnData.value.notes
      },
      return_lines: returnLines.value.map(line => ({
        item_id: line.item_id,
        expected_quantity: line.expected_quantity,
        lot_number: line.lot_number
      }))
    }

    const response = await axios.post('/api/v1/returns', payload)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '반품이 등록되었습니다.',
      life: 3000
    })

    router.push({ name: 'return-detail', params: { id: response.data.data.id } })
  } catch (error) {
    console.error('Error creating return:', error)
    toast.add({
      severity: 'error',
      summary: '오류',
      detail: '반품 등록에 실패했습니다.',
      life: 3000
    })
  }
}

const goToList = () => {
  router.push({ name: 'returns' })
}

onMounted(() => {
  loadPartners()
  loadOutbounds()
})
</script>

<style scoped>
.return-create-page {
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

.wizard-container {
  max-width: 1200px;
  margin: 0 auto;
}

.step-card {
  margin-top: 2rem;
}

.form-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 1.5rem;
  margin-bottom: 2rem;
}

.form-item {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.form-item.full-width {
  grid-column: 1 / -1;
}

.form-item label {
  font-size: 0.875rem;
  font-weight: 500;
  color: #475569;
}

.add-item-section {
  margin-bottom: 1.5rem;
}

.step-actions {
  display: flex;
  gap: 1rem;
  justify-content: flex-end;
  margin-top: 2rem;
  padding-top: 1rem;
  border-top: 1px solid #e2e8f0;
}
</style>
