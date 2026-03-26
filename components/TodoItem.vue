<script setup lang="ts">
import type { TodoItem } from '~/types'

interface Props {
  todo: TodoItem
  index: number
}

const props = defineProps<Props>()
const emit = defineEmits<{
  toggle: [id: string]
  updateText: [id: string, text: string]
  delete: [id: string]
  addAfter: [id: string]
}>()

const inputRef = ref<HTMLInputElement | null>(null)

const localText = ref(props.todo.text)

watch(
  () => props.todo.text,
  (val) => {
    if (val !== localText.value) localText.value = val
  }
)

let blurTimer: ReturnType<typeof setTimeout>

function onInput(e: Event) {
  const val = (e.target as HTMLInputElement).value
  localText.value = val
  clearTimeout(blurTimer)
  blurTimer = setTimeout(() => {
    emit('updateText', props.todo.id, val)
  }, 400)
}

function onBlur() {
  clearTimeout(blurTimer)
  emit('updateText', props.todo.id, localText.value)
}

function onKeydown(e: KeyboardEvent) {
  if (e.key === 'Enter') {
    e.preventDefault()
    emit('addAfter', props.todo.id)
  }
}

defineExpose({ focus: () => inputRef.value?.focus() })
</script>

<template>
  <div class="todo-item" :class="{ 'todo-item--done': todo.completed }">
    <div class="todo-item__drag-handle" aria-hidden="true">
      <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
        <circle cx="9" cy="6" r="1" fill="currentColor" />
        <circle cx="15" cy="6" r="1" fill="currentColor" />
        <circle cx="9" cy="12" r="1" fill="currentColor" />
        <circle cx="15" cy="12" r="1" fill="currentColor" />
        <circle cx="9" cy="18" r="1" fill="currentColor" />
        <circle cx="15" cy="18" r="1" fill="currentColor" />
      </svg>
    </div>

    <input
      type="checkbox"
      class="checkbox"
      :checked="todo.completed"
      :aria-label="`Задача ${index + 1}`"
      @change="emit('toggle', todo.id)"
    />

    <input
      ref="inputRef"
      type="text"
      class="todo-item__input"
      :value="localText"
      placeholder="Текст задачи..."
      :class="{ 'todo-item__input--done': todo.completed }"
      @input="onInput"
      @blur="onBlur"
      @keydown="onKeydown"
    />

    <button
      class="btn btn--icon btn--sm todo-item__delete"
      data-tooltip="Удалить задачу"
      @click="emit('delete', todo.id)"
    >
      <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <line x1="18" y1="6" x2="6" y2="18" />
        <line x1="6" y1="6" x2="18" y2="18" />
      </svg>
    </button>
  </div>
</template>

<style lang="scss" scoped>
.todo-item {
  @include flex(row, center, flex-start, $spacing-sm);
  padding: 6px $spacing-sm;
  border-radius: $radius-md;
  transition: background $tr;

  &:hover {
    background: $surface-hover;

    .todo-item__drag-handle {
      opacity: 1;
    }

    .todo-item__delete {
      opacity: 1;
    }
  }

  &--done {
    .todo-item__input {
      color: $text-muted;
      text-decoration: line-through;
    }
  }

  &__drag-handle {
    color: $text-muted;
    opacity: 0;
    cursor: grab;
    flex-shrink: 0;
    transition: opacity $tr;
    padding: 2px;

    &:active {
      cursor: grabbing;
    }
  }

  &__input {
    flex: 1;
    border: none;
    background: transparent;
    font-size: $font-base;
    color: $text;
    padding: 4px 0;
    outline: none;
    min-width: 0;
    font-family: $font;
    transition: color $tr;

    &::placeholder {
      color: $text-muted;
    }

    &--done {
      text-decoration: line-through;
      color: $text-muted;
    }
  }

  &__delete {
    opacity: 0;
    flex-shrink: 0;
    color: $text-muted;
    border-color: transparent;
    transition: opacity $tr, background $tr, color $tr;

    &:hover {
      background: $danger-bg;
      color: $danger;
      opacity: 1 !important;
    }

    @include mobile {
      opacity: 1;
    }
  }
}
</style>
