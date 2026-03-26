<script setup lang="ts">
interface Props {
  showBack?: boolean
}

withDefaults(defineProps<Props>(), {
  showBack: false
})

const router = useRouter()
</script>

<template>
  <header class="app-header">
    <div class="app-header__inner container">
      <div class="app-header__left">
        <button
          v-if="showBack"
          class="btn btn--ghost btn--icon"
          data-tooltip="Назад"
          @click="router.push('/')"
        >
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M19 12H5M12 19l-7-7 7-7" />
          </svg>
        </button>

        <nuxt-link to="/" class="app-header__logo">
          <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" />
            <polyline points="14 2 14 8 20 8" />
            <line x1="16" y1="13" x2="8" y2="13" />
            <line x1="16" y1="17" x2="8" y2="17" />
            <polyline points="10 9 9 9 8 9" />
          </svg>
          <span>NotesApp</span>
        </nuxt-link>
      </div>

      <div class="app-header__actions">
        <slot />
      </div>
    </div>
  </header>
</template>

<style lang="scss" scoped>
.app-header {
  position: sticky;
  top: 0;
  z-index: 50;
  background: rgba($surface, 0.92);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border-bottom: 1px solid $border;

  &__inner {
    @include flex(row, center, space-between);
    height: 64px;
    gap: $spacing-md;
  }

  &__left {
    @include flex(row, center, flex-start, $spacing-sm);
    min-width: 0;
  }

  &__logo {
    @include flex(row, center, flex-start, $spacing-sm);
    font-size: $font-lg;
    font-weight: 700;
    color: $primary;
    text-decoration: none;
    transition: opacity $tr;

    &:hover {
      opacity: 0.8;
    }

    svg {
      color: $primary;
      flex-shrink: 0;
    }

    @include mobile {
      span {
        display: none;
      }
    }
  }

  &__actions {
    @include flex(row, center, flex-end, $spacing-sm);
    flex-shrink: 0;
  }
}
</style>
