<script setup lang="ts">
interface Props {
  isOpen: boolean;
  title: string;
  message: string;
  confirmText?: string;
  cancelText?: string;
  variant?: "danger" | "primary";
}

const props = withDefaults(defineProps<Props>(), {
  confirmText: "Подтвердить",
  cancelText: "Отмена",
  variant: "danger",
});

const emit = defineEmits<{
  confirm: [];
  cancel: [];
}>();

const handleKeydown = (e: KeyboardEvent) => {
  if (e.key === "Escape" && props.isOpen) emit("cancel");
};

onMounted(() => document.addEventListener("keydown", handleKeydown));
onUnmounted(() => document.removeEventListener("keydown", handleKeydown));

watch(
  () => props.isOpen,
  (val) => {
    if (val) document.body.style.overflow = "hidden";
    else document.body.style.overflow = "";
  },
);
</script>

<template>
  <Teleport to="body">
    <Transition name="modal">
      <div
        v-if="isOpen"
        class="modal"
        role="dialog"
        aria-modal="true"
        @mousedown.self="emit('cancel')"
      >
        <div class="modal__box">
          <div class="modal__header">
            <div class="modal__icon" :class="`modal__icon--${variant}`">
              <svg
                v-if="variant === 'danger'"
                width="22"
                height="22"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="2"
                stroke-linecap="round"
                stroke-linejoin="round"
              >
                <path
                  d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"
                />
                <line x1="12" y1="9" x2="12" y2="13" />
                <line x1="12" y1="17" x2="12.01" y2="17" />
              </svg>
              <svg
                v-else
                width="22"
                height="22"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="2"
                stroke-linecap="round"
                stroke-linejoin="round"
              >
                <circle cx="12" cy="12" r="10" />
                <line x1="12" y1="8" x2="12" y2="12" />
                <line x1="12" y1="16" x2="12.01" y2="16" />
              </svg>
            </div>
            <h3 class="modal__title">{{ title }}</h3>
          </div>

          <p class="modal__message">{{ message }}</p>

          <div class="modal__footer">
            <button class="btn btn--ghost" @click="emit('cancel')">
              {{ cancelText }}
            </button>
            <button
              class="btn"
              :class="`btn--${variant}`"
              @click="emit('confirm')"
            >
              {{ confirmText }}
            </button>
          </div>
        </div>
      </div>
    </Transition>
  </Teleport>
</template>

<style lang="scss" scoped>
.modal {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.45);
  @include flex(row, center, center);
  z-index: 1000;
  padding: $spacing-md;

  &__box {
    @include card;
    width: 100%;
    max-width: 420px;
    padding: $spacing-xl;
    @include flex(column, stretch, flex-start, $spacing-lg);
  }

  &__header {
    @include flex(row, flex-start, flex-start, $spacing-md);
  }

  &__icon {
    width: 44px;
    height: 44px;
    border-radius: $radius-md;
    flex-shrink: 0;
    @include flex(row, center, center);

    &--danger {
      background: $danger-bg;
      color: $danger;
    }

    &--primary {
      background: $primary-bg;
      color: $primary;
    }
  }

  &__title {
    font-size: $font-lg;
    font-weight: 600;
    color: $text;
    padding-top: $spacing-xs;
    line-height: 1.4;
  }

  &__message {
    font-size: $font-sm;
    color: $text-secondary;
    line-height: 1.6;
    padding-left: 60px;

    @include mobile {
      padding-left: 0;
    }
  }

  &__footer {
    @include flex(row, center, flex-end, $spacing-sm);
    padding-left: 60px;

    @include mobile {
      padding-left: 0;
      flex-direction: column-reverse;

      .btn {
        width: 100%;
        justify-content: center;
      }
    }
  }
}
</style>
