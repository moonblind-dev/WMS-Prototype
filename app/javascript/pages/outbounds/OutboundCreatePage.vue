<template>
  <div class="outbound-create">
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-2xl font-bold text-gray-800">출고 등록</h1>
      <Button
        label="목록으로"
        icon="pi pi-list"
        severity="secondary"
        @click="goToList"
      />
    </div>

    <div class="card">
      <form @submit.prevent="handleSubmit">
        <!-- 기본 정보 -->
        <div class="grid grid-cols-2 gap-4 mb-6">
          <div class="form-field">
            <label for="partner_id" class="form-label required">고객</label>
            <Dropdown
              id="partner_id"
              v-model="form.partner_id"
              :options="customers"
              optionLabel="name"
              optionValue="id"
              :class="{ 'p-invalid': errors.partner_id }"
              placeholder="고객 선택"
              class="w-full"
              filter
              required
            />
            <small v-if="errors.partner_id" class="p-error">{{ errors.partner_id }}</small>
          </div>

          <div class="form-field">
            <label for="expected_date" class="form-label required">출고 예정일</label>
            <Calendar
              id="expected_date"
              v-model="form.expected_date"
              :class="{ 'p-invalid': errors.expected_date }"
              dateFormat="yy-mm-dd"
              :minDate="new Date()"
              class="w-full"
              required
            />
            <small v-if="errors.expected_date" class="p-error">{{ errors.expected_date }}</small>
          </div>
        </div>

        <div class="grid grid-cols-2 gap-4 mb-6">
          <div class="form-field">
            <label for="priority" class="form-label required">우선순위</label>
            <Dropdown
              id="priority"
              v-model="form.priority"
              :options="priorities"
              optionLabel="label"
              optionValue="value"
              :class="{ 'p-invalid': errors.priority }"
              placeholder="선택"
              class="w-full"
              required
            />
            <small v-if="errors.priority" class="p-error">{{ errors.priority }}</small>
          </div>

          <div class="form-field">
            <label for="shipping_address" class="form-label">배송 주소</label>
            <InputText
              id="shipping_address"
              v-model="form.shipping_address"
              class="w-full"
              placeholder="배송지 주소"
            />
          </div>
        </div>

        <!-- 출고 라인 -->
        <h3 class="text-lg font-semibold mb-4 mt-6">출고 품목</h3>
        <div class="border rounded p-4 mb-4">
          <div v-for="(line, index) in form.outbound_lines_attributes" :key="index" class="grid grid-cols-12 gap-2 mb-3">
            <div class="col-span-5">
              <Dropdown
                v-model="line.item_id"
                :options="items"
                optionLabel="name"
                optionValue="id"
                placeholder="품목 선택"
                class="w-full"
                filter
                required
              >
                <template #option="{ option }">
                  <div>
                    <div>{{ option.name }}</div>
                    <small class="text-gray-500">{{ option.item_code }}</small>
                  </div>
                </template>
              </Dropdown>
            </div>
            <div class="col-span-3">
              <InputNumber
                v-model="line.ordered_quantity"
                :min="1"
                placeholder="수량"
                class="w-full"
                required
              />
            </div>
            <div class="col-span-3">
              <span class="text-gray-500">{{ getItemUnit(line.item_id) }}</span>
            </div>
            <div class="col-span-1 flex items-center">
              <Button
                icon="pi pi-trash"
                severity="danger"
                text
                @click="removeLine(index)"
                type="button"
                :disabled="form.outbound_lines_attributes.length === 1"
              />
            </div>
          </div>

          <Button
            label="품목 추가"
            icon="pi pi-plus"
            severity="secondary"
            size="small"
            @click="addLine"
            type="button"
            class="mt-2"
          />
        </div>

        <!-- 비고 -->
        <div class="form-field mb-6">
          <label for="notes" class="form-label">비고</label>
          <Textarea
            id="notes"
            v-model="form.notes"
            rows="3"
            class="w-full"
          />
        </div>

        <!-- 버튼 -->
        <div class="flex justify-end gap-2 pt-4 border-t">
          <Button
            label="취소"
            severity="secondary"
            @click="goToList"
            type="button"
          />
          <Button
            label="등록"
            type="submit"
            :loading="submitting"
          />
        </div>
      </form>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/services/api'
import InputText from 'primevue/inputtext'
import Textarea from 'primevue/textarea'
import InputNumber from 'primevue/inputnumber'
import Dropdown from 'primevue/dropdown'
import Calendar from 'primevue/calendar'
import Button from 'primevue/button'

const router = useRouter()
const toast = useToast()

const form = ref({
  partner_id: null,
  expected_date: new Date(),
  priority: 1,
  shipping_address: '',
  notes: '',
  outbound_lines_attributes: [
    { item_id: null, ordered_quantity: 1 }
  ]
})

const errors = ref({})
const submitting = ref(false)
const customers = ref([])
const items = ref([])

const priorities = [
  { label: '긴급', value: 1 },
  { label: '높음', value: 2 },
  { label: '보통', value: 3 },
  { label: '낮음', value: 4 }
]

function getItemUnit(itemId) {
  const item = items.value.find(i => i.id === itemId)
  return item?.unit || ''
}

function addLine() {
  form.value.outbound_lines_attributes.push({
    item_id: null,
    ordered_quantity: 1
  })
}

function removeLine(index) {
  if (form.value.outbound_lines_attributes.length > 1) {
    form.value.outbound_lines_attributes.splice(index, 1)
  }
}

async function fetchCustomers() {
  try {
    const response = await api.get('/api/v1/partners', {
      params: { q: { partner_type_eq: 'customer' }, per_page: 100 }
    })
    customers.value = response.data.data || []
  } catch (error) {
    console.error('Failed to fetch customers:', error)
  }
}

async function fetchItems() {
  try {
    const response = await api.get('/api/v1/items', {
      params: { q: { active_eq: true }, per_page: 100 }
    })
    items.value = response.data.data || []
  } catch (error) {
    console.error('Failed to fetch items:', error)
  }
}

async function handleSubmit() {
  errors.value = {}
  submitting.value = true

  try {
    // 날짜를 YYYY-MM-DD 형식으로 변환
    const expectedDate = form.value.expected_date instanceof Date
      ? form.value.expected_date.toISOString().split('T')[0]
      : form.value.expected_date

    // 출고 라인에 line_number 추가
    const outboundLinesWithLineNumber = form.value.outbound_lines_attributes.map((line, index) => ({
      ...line,
      line_number: index + 1
    }))

    const payload = {
      outbound: {
        ...form.value,
        expected_date: expectedDate,
        outbound_lines_attributes: outboundLinesWithLineNumber
      }
    }

    await api.post('/api/v1/outbounds', payload)

    toast.add({
      severity: 'success',
      summary: '성공',
      detail: '출고가 등록되었습니다.',
      life: 3000
    })

    goToList()
  } catch (error) {
    console.error('Failed to create outbound:', error)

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
        detail: '출고 등록에 실패했습니다.',
        life: 3000
      })
    }
  } finally {
    submitting.value = false
  }
}

function goToList() {
  router.push({ name: 'outbounds' })
}

onMounted(async () => {
  await Promise.all([
    fetchCustomers(),
    fetchItems()
  ])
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
