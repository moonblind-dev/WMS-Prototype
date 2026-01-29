<template>
  <div class="barcode-input">
    <span class="p-input-icon-left w-full">
      <i class="pi pi-barcode"></i>
      <InputText
        ref="inputRef"
        :model-value="modelValue"
        :placeholder="placeholder"
        :disabled="disabled"
        class="w-full"
        @keydown.enter="handleScan"
        @update:model-value="handleInput"
      />
    </span>
    <Button
      v-if="showButton"
      icon="pi pi-search"
      severity="primary"
      @click="handleScan"
      :disabled="disabled || !modelValue"
    />
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import InputText from 'primevue/inputtext'
import Button from 'primevue/button'

const props = defineProps({
  modelValue: {
    type: String,
    default: ''
  },
  placeholder: {
    type: String,
    default: '바코드를 스캔하세요'
  },
  showButton: {
    type: Boolean,
    default: true
  },
  autoFocus: {
    type: Boolean,
    default: true
  },
  clearAfterScan: {
    type: Boolean,
    default: true
  },
  disabled: {
    type: Boolean,
    default: false
  }
})

const emit = defineEmits(['scan', 'update:modelValue'])

const inputRef = ref(null)

function handleScan() {
  if (props.modelValue && props.modelValue.trim()) {
    emit('scan', props.modelValue.trim())
    if (props.clearAfterScan) {
      emit('update:modelValue', '')
    }
  }
}

function handleInput(value) {
  emit('update:modelValue', value)
}

function focus() {
  inputRef.value?.$el?.focus()
}

function clear() {
  emit('update:modelValue', '')
}

onMounted(() => {
  if (props.autoFocus) {
    focus()
  }
})

defineExpose({ focus, clear })
</script>

<style scoped>
.barcode-input {
  display: flex;
  gap: 0.5rem;
  align-items: center;
}
</style>
