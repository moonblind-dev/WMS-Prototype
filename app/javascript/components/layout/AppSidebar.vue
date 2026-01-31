<template>
  <aside class="sidebar" :class="{ hidden: !visible }">
    <nav class="sidebar-nav">
      <ul class="nav-list">
        <li class="nav-section">대시보드</li>
        <li>
          <router-link to="/" class="nav-link" exact-active-class="active">
            <i class="pi pi-home"></i>
            <span>홈</span>
          </router-link>
        </li>

        <li class="nav-section">재고 관리</li>
        <li>
          <router-link to="/inventories" class="nav-link" active-class="active">
            <i class="pi pi-box"></i>
            <span>재고 조회</span>
          </router-link>
        </li>
        <li>
          <router-link to="/inventories/by-item" class="nav-link" active-class="active">
            <i class="pi pi-tag"></i>
            <span>품목별 조회</span>
          </router-link>
        </li>
        <li>
          <router-link to="/inventories/by-location" class="nav-link" active-class="active">
            <i class="pi pi-map-marker"></i>
            <span>로케이션별 조회</span>
          </router-link>
        </li>
        <li>
          <router-link to="/inventories/low-stock" class="nav-link" active-class="active">
            <i class="pi pi-exclamation-triangle"></i>
            <span>안전재고 미달</span>
          </router-link>
        </li>
        <li>
          <router-link to="/transfers" class="nav-link" active-class="active">
            <i class="pi pi-arrows-h"></i>
            <span>재고 이동</span>
          </router-link>
        </li>
        <li>
          <router-link to="/cycle-counts" class="nav-link" active-class="active">
            <i class="pi pi-check-square"></i>
            <span>재고 실사</span>
          </router-link>
        </li>
        <li>
          <router-link to="/adjustments" class="nav-link" active-class="active">
            <i class="pi pi-sliders-h"></i>
            <span>재고 조정 이력</span>
          </router-link>
        </li>
        <li>
          <router-link to="/inventories/adjustment" class="nav-link" active-class="active">
            <i class="pi pi-pencil"></i>
            <span>재고 조정 실행</span>
          </router-link>
        </li>

        <li class="nav-section">입출고 관리</li>
        <li>
          <router-link to="/inbounds" class="nav-link" active-class="active">
            <i class="pi pi-download"></i>
            <span>입고 관리</span>
          </router-link>
        </li>
        <li>
          <router-link to="/outbounds" class="nav-link" active-class="active">
            <i class="pi pi-upload"></i>
            <span>출고 관리</span>
          </router-link>
        </li>
        <li>
          <router-link to="/returns" class="nav-link" active-class="active">
            <i class="pi pi-replay"></i>
            <span>반품 관리</span>
          </router-link>
        </li>

        <li class="nav-section">마스터 데이터</li>
        <li>
          <router-link to="/items" class="nav-link" active-class="active">
            <i class="pi pi-tag"></i>
            <span>품목 관리</span>
          </router-link>
        </li>
        <li>
          <router-link to="/locations" class="nav-link" active-class="active">
            <i class="pi pi-map-marker"></i>
            <span>로케이션 관리</span>
          </router-link>
        </li>
        <li>
          <router-link to="/partners" class="nav-link" active-class="active">
            <i class="pi pi-users"></i>
            <span>거래처 관리</span>
          </router-link>
        </li>

        <li class="nav-section">리포트</li>
        <li>
          <router-link to="/reports/transactions" class="nav-link" active-class="active">
            <i class="pi pi-chart-line"></i>
            <span>입출고 이력</span>
          </router-link>
        </li>

        <li class="nav-section">시스템</li>
        <li>
          <router-link to="/users" class="nav-link" active-class="active">
            <i class="pi pi-users"></i>
            <span>사용자 관리</span>
          </router-link>
        </li>
      </ul>
    </nav>
  </aside>
</template>

<script setup>
defineProps({
  visible: {
    type: Boolean,
    default: true
  }
})
</script>

<style scoped>
.sidebar {
  position: fixed;
  top: 60px;
  left: 0;
  bottom: 0;
  width: 250px;
  background: white;
  border-right: 1px solid #e2e8f0;
  overflow-y: auto;
  transition: transform 0.3s ease;
  z-index: 999;
}

.sidebar.hidden {
  transform: translateX(-100%);
}

.sidebar-nav {
  padding: 1rem 0;
}

.nav-list {
  list-style: none;
  padding: 0;
  margin: 0;
}

.nav-section {
  padding: 0.75rem 1.5rem 0.5rem;
  font-size: 0.75rem;
  font-weight: 600;
  color: #94a3b8;
  text-transform: uppercase;
  letter-spacing: 0.05em;
}

.nav-link {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.75rem 1.5rem;
  color: #475569;
  text-decoration: none;
  transition: all 0.2s ease;
}

.nav-link:hover {
  background: #f1f5f9;
  color: #1e40af;
}

.nav-link.active {
  background: #eff6ff;
  color: #1e40af;
  border-right: 3px solid #1e40af;
}

.nav-link i {
  font-size: 1.125rem;
}

@media (max-width: 768px) {
  .sidebar {
    transform: translateX(-100%);
  }

  .sidebar:not(.hidden) {
    transform: translateX(0);
  }
}
</style>
