<template>
  <DataTable
    :value="data"
    :lazy="true"
    :paginator="true"
    :rows="perPage"
    :totalRecords="totalRecords"
    :loading="loading"
    :rowsPerPageOptions="[10, 20, 50]"
    :first="first"
    @page="onPage"
    @sort="onSort"
    dataKey="id"
    paginatorTemplate="FirstPageLink PrevPageLink PageLinks NextPageLink LastPageLink RowsPerPageDropdown"
    currentPageReportTemplate="{first} - {last} / {totalRecords}"
    responsiveLayout="scroll"
    stripedRows
  >
    <slot />
    <template #empty>
      <div class="text-center py-8 text-gray-500">
        데이터가 없습니다.
      </div>
    </template>
    <template #loading>
      <div class="text-center py-8">
        <i class="pi pi-spin pi-spinner text-2xl"></i>
      </div>
    </template>
  </DataTable>
</template>

<script setup>
import { computed } from 'vue'
import DataTable from 'primevue/datatable'

const props = defineProps({
  data: {
    type: Array,
    default: () => []
  },
  totalRecords: {
    type: Number,
    default: 0
  },
  loading: {
    type: Boolean,
    default: false
  },
  perPage: {
    type: Number,
    default: 20
  },
  currentPage: {
    type: Number,
    default: 1
  }
})

const emit = defineEmits(['page-change', 'sort-change'])

const first = computed(() => (props.currentPage - 1) * props.perPage)

function onPage(event) {
  emit('page-change', {
    page: event.page + 1,
    perPage: event.rows
  })
}

function onSort(event) {
  emit('sort-change', {
    sortField: event.sortField,
    sortOrder: event.sortOrder === 1 ? 'asc' : 'desc'
  })
}
</script>
