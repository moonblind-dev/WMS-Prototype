import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

// Layouts
import AppLayout from '@/components/layout/AppLayout.vue'

// Pages
const LoginPage = () => import('@/pages/LoginPage.vue')
const DashboardPage = () => import('@/pages/DashboardPage.vue')

// 재고 관리
const InventoryListPage = () => import('@/pages/inventories/InventoryListPage.vue')
const InventoryDetailPage = () => import('@/pages/inventories/InventoryDetailPage.vue')
const InventoryByItemPage = () => import('@/pages/inventories/InventoryByItemPage.vue')
const InventoryByLocationPage = () => import('@/pages/inventories/InventoryByLocationPage.vue')
const LowStockPage = () => import('@/pages/inventories/LowStockPage.vue')
const InventoryAdjustmentPage = () => import('@/pages/inventories/InventoryAdjustmentPage.vue')

// 입고 관리
const InboundListPage = () => import('@/pages/inbounds/InboundListPage.vue')
const InboundCreatePage = () => import('@/pages/inbounds/InboundCreatePage.vue')
const InboundDetailPage = () => import('@/pages/inbounds/InboundDetailPage.vue')
const ReceivingPage = () => import('@/pages/inbounds/ReceivingPage.vue')
const PutawayPage = () => import('@/pages/inbounds/PutawayPage.vue')

// 출고 관리
const OutboundListPage = () => import('@/pages/outbounds/OutboundListPage.vue')
const OutboundDetailPage = () => import('@/pages/outbounds/OutboundDetailPage.vue')
const OutboundCreatePage = () => import('@/pages/outbounds/OutboundCreatePage.vue')
const PickingPage = () => import('@/pages/outbounds/PickingPage.vue')
const PackingPage = () => import('@/pages/outbounds/PackingPage.vue')

// 마스터 데이터
const ItemListPage = () => import('@/pages/items/ItemListPage.vue')
const ItemFormPage = () => import('@/pages/items/ItemFormPage.vue')
const LocationListPage = () => import('@/pages/locations/LocationListPage.vue')
const LocationFormPage = () => import('@/pages/locations/LocationFormPage.vue')
const PartnerListPage = () => import('@/pages/partners/PartnerListPage.vue')
const PartnerFormPage = () => import('@/pages/partners/PartnerFormPage.vue')

// 리포트
const TransactionHistoryPage = () => import('@/pages/reports/TransactionHistoryPage.vue')

// 사용자 관리
const UserListPage = () => import('@/pages/users/UserListPage.vue')
const UserFormPage = () => import('@/pages/users/UserFormPage.vue')

// 재고 이동
const TransferListPage = () => import('@/pages/transfers/TransferListPage.vue')
const TransferCreatePage = () => import('@/pages/transfers/TransferCreatePage.vue')
const TransferExecutePage = () => import('@/pages/transfers/TransferExecutePage.vue')

// 재고 조정
const AdjustmentListPage = () => import('@/pages/adjustments/AdjustmentListPage.vue')

// 재고 실사
const CycleCountListPage = () => import('@/pages/cycle_counts/CycleCountListPage.vue')
const CycleCountCreatePage = () => import('@/pages/cycle_counts/CycleCountCreatePage.vue')
const CycleCountDetailPage = () => import('@/pages/cycle_counts/CycleCountDetailPage.vue')
const CycleCountExecutePage = () => import('@/pages/cycle_counts/CycleCountExecutePage.vue')

// 반품 관리
const ReturnListPage = () => import('@/pages/returns/ReturnListPage.vue')
const ReturnCreatePage = () => import('@/pages/returns/ReturnCreatePage.vue')
const ReturnDetailPage = () => import('@/pages/returns/ReturnDetailPage.vue')
const ReturnReceivePage = () => import('@/pages/returns/ReturnReceivePage.vue')
const ReturnInspectPage = () => import('@/pages/returns/ReturnInspectPage.vue')

// 에러 페이지
const NotFoundPage = () => import('@/pages/NotFoundPage.vue')

const routes = [
  {
    path: '/login',
    name: 'login',
    component: LoginPage,
    meta: { requiresAuth: false }
  },
  {
    path: '/',
    component: AppLayout,
    meta: { requiresAuth: true },
    children: [
      {
        path: '',
        name: 'dashboard',
        component: DashboardPage
      },
      // 재고 관리
      {
        path: 'inventories',
        name: 'inventories',
        component: InventoryListPage
      },
      {
        path: 'inventories/by-item',
        name: 'inventory-by-item',
        component: InventoryByItemPage
      },
      {
        path: 'inventories/by-location',
        name: 'inventory-by-location',
        component: InventoryByLocationPage
      },
      {
        path: 'inventories/low-stock',
        name: 'low-stock',
        component: LowStockPage
      },
      {
        path: 'inventories/adjustment',
        name: 'inventory-adjustment',
        component: InventoryAdjustmentPage
      },
      {
        path: 'inventories/:id',
        name: 'inventory-detail',
        component: InventoryDetailPage
      },
      // 입고 관리
      {
        path: 'inbounds',
        name: 'inbounds',
        component: InboundListPage
      },
      {
        path: 'inbounds/create',
        name: 'inbound-create',
        component: InboundCreatePage
      },
      {
        path: 'inbounds/:id',
        name: 'inbound-detail',
        component: InboundDetailPage
      },
      {
        path: 'inbounds/:id/receiving',
        name: 'inbound-receiving',
        component: ReceivingPage
      },
      {
        path: 'inbounds/:id/putaway',
        name: 'inbound-putaway',
        component: PutawayPage
      },
      // 출고 관리
      {
        path: 'outbounds',
        name: 'outbounds',
        component: OutboundListPage
      },
      {
        path: 'outbounds/create',
        name: 'outbound-create',
        component: OutboundCreatePage
      },
      {
        path: 'outbounds/:id',
        name: 'outbound-detail',
        component: OutboundDetailPage
      },
      {
        path: 'outbounds/:id/picking',
        name: 'outbound-picking',
        component: PickingPage
      },
      {
        path: 'outbounds/:id/packing',
        name: 'outbound-packing',
        component: PackingPage
      },
      // 마스터 데이터
      {
        path: 'items',
        name: 'items',
        component: ItemListPage
      },
      {
        path: 'items/create',
        name: 'item-create',
        component: ItemFormPage
      },
      {
        path: 'items/:id/edit',
        name: 'item-edit',
        component: ItemFormPage
      },
      {
        path: 'locations',
        name: 'locations',
        component: LocationListPage
      },
      {
        path: 'locations/create',
        name: 'location-create',
        component: LocationFormPage
      },
      {
        path: 'locations/:id/edit',
        name: 'location-edit',
        component: LocationFormPage
      },
      {
        path: 'partners',
        name: 'partners',
        component: PartnerListPage
      },
      {
        path: 'partners/create',
        name: 'partner-create',
        component: PartnerFormPage
      },
      {
        path: 'partners/:id/edit',
        name: 'partner-edit',
        component: PartnerFormPage
      },
      // 리포트
      {
        path: 'reports/transactions',
        name: 'transaction-history',
        component: TransactionHistoryPage
      },
      // 사용자 관리
      {
        path: 'users',
        name: 'users',
        component: UserListPage
      },
      {
        path: 'users/create',
        name: 'user-create',
        component: UserFormPage
      },
      {
        path: 'users/:id/edit',
        name: 'user-edit',
        component: UserFormPage
      },
      // 재고 이동
      {
        path: 'transfers',
        name: 'transfers',
        component: TransferListPage
      },
      {
        path: 'transfers/create',
        name: 'transfer-create',
        component: TransferCreatePage
      },
      {
        path: 'transfers/:id/execute',
        name: 'transfer-execute',
        component: TransferExecutePage
      },
      // 재고 조정
      {
        path: 'adjustments',
        name: 'adjustments',
        component: AdjustmentListPage
      },
      // 재고 실사
      {
        path: 'cycle-counts',
        name: 'cycle-counts',
        component: CycleCountListPage
      },
      {
        path: 'cycle-counts/create',
        name: 'cycle-count-create',
        component: CycleCountCreatePage
      },
      {
        path: 'cycle-counts/:id',
        name: 'cycle-count-detail',
        component: CycleCountDetailPage
      },
      {
        path: 'cycle-counts/:id/execute',
        name: 'cycle-count-execute',
        component: CycleCountExecutePage
      },
      // 반품 관리
      {
        path: 'returns',
        name: 'returns',
        component: ReturnListPage
      },
      {
        path: 'returns/create',
        name: 'return-create',
        component: ReturnCreatePage
      },
      {
        path: 'returns/:id',
        name: 'return-detail',
        component: ReturnDetailPage
      },
      {
        path: 'returns/:id/receive',
        name: 'return-receive',
        component: ReturnReceivePage
      },
      {
        path: 'returns/:id/inspect',
        name: 'return-inspect',
        component: ReturnInspectPage
      }
    ]
  },
  {
    path: '/:pathMatch(.*)*',
    name: 'not-found',
    component: NotFoundPage,
    meta: { requiresAuth: false }
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

// 네비게이션 가드
router.beforeEach((to, from, next) => {
  const authStore = useAuthStore()

  if (to.meta.requiresAuth && !authStore.isAuthenticated) {
    next({ name: 'login', query: { redirect: to.fullPath } })
  } else if (to.name === 'login' && authStore.isAuthenticated) {
    next({ name: 'dashboard' })
  } else {
    next()
  }
})

export default router
