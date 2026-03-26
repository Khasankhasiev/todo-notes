<script setup lang="ts">
import type { Note } from '~/types'

interface Props {
  note: Note
}

const props = defineProps<Props>()
const emit = defineEmits<{
  edit: [id: string]
  delete: [id: string]
}>()

const MAX_TODOS = 3
const visibleTodos = computed(() => props.note.todos.slice(0, MAX_TODOS))
const hiddenCount = computed(() => Math.max(0, props.note.todos.length - MAX_TODOS))

const completedCount = computed(() => props.note.todos.filter((t) => t.completed).length)
const totalCount = computed(() => props.note.todos.length)
const progress = computed(() =>
  totalCount.value > 0 ? Math.round((completedCount.value / totalCount.value) * 100) : 0
)

const formattedDate = computed(() => {
  const d = new Date(props.note.updatedAt || props.note.createdAt)
  return d.toLocaleDateString('ru-RU', { day: 'numeric', month: 'short', year: 'numeric' })
})
</script>

<template>
  <article class="note-card">
    <div class="note-card__body" @click="emit('edit', note.id)">
      <h2 class="note-card__title">
        {{ note.title || 'Без названия' }}
      </h2>

      <div v-if="totalCount > 0" class="note-card__progress">
        <div class="note-card__progress-bar">
          <div class="note-card__progress-fill" :style="{ width: `${progress}%` }" />
        </div>
        <span class="note-card__progress-text">{{ completedCount }}/{{ totalCount }}</span>
      </div>

      <ul v-if="visibleTodos.length > 0" class="note-card__todos">
        <li
          v-for="todo in visibleTodos"
          :key="todo.id"
          class="note-card__todo"
          :class="{ 'note-card__todo--done': todo.completed }"
        >
          <span class="note-card__todo-dot" :class="{ 'note-card__todo-dot--done': todo.completed }" />
          <span class="note-card__todo-text">{{ todo.text || '...' }}</span>
        </li>
        <li v-if="hiddenCount > 0" class="note-card__todo note-card__todo--more">
          и ещё {{ hiddenCount }} {{ hiddenCount === 1 ? 'задача' : hiddenCount < 5 ? 'задачи' : 'задач' }}...
        </li>
      </ul>

      <p v-else class="note-card__empty">Нет задач</p>
    </div>

    <div class="note-card__footer">
      <span class="note-card__date">{{ formattedDate }}</span>
      <div class="note-card__actions">
        <button
          class="btn btn--ghost btn--icon btn--sm"
          data-tooltip="Редактировать"
          @click.stop="emit('edit', note.id)"
        >
          <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7" />
            <path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z" />
          </svg>
        </button>
        <button
          class="btn btn--icon btn--sm note-card__delete-btn"
          data-tooltip="Удалить"
          @click.stop="emit('delete', note.id)"
        >
          <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <polyline points="3 6 5 6 21 6" />
            <path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6" />
            <path d="M10 11v6M14 11v6" />
            <path d="M9 6V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2" />
          </svg>
        </button>
      </div>
    </div>
  </article>
</template>

<style lang="scss" scoped>
.note-card {
  @include card(true);
  @include flex(column, stretch, space-between);
  cursor: pointer;
  overflow: hidden;
  min-height: 200px;

  &__body {
    padding: $spacing-lg;
    flex: 1;
  }

  &__title {
    font-size: $font-lg;
    font-weight: 600;
    color: $text;
    @include truncate(2);
    margin-bottom: $spacing-md;
    line-height: 1.4;
    min-height: 2.8em;
  }

  &__progress {
    @include flex(row, center, flex-start, $spacing-sm);
    margin-bottom: $spacing-sm;
  }

  &__progress-bar {
    flex: 1;
    height: 5px;
    background: $border;
    border-radius: $radius-full;
    overflow: hidden;
  }

  &__progress-fill {
    height: 100%;
    background: linear-gradient(90deg, $primary, $primary-light);
    border-radius: $radius-full;
    transition: width 0.4s ease;
  }

  &__progress-text {
    font-size: $font-xs;
    color: $text-muted;
    white-space: nowrap;
  }

  &__todos {
    list-style: none;
    @include flex(column, stretch, flex-start, 6px);
  }

  &__todo {
    @include flex(row, flex-start, flex-start, $spacing-sm);
    font-size: $font-sm;
    color: $text-secondary;
    min-height: 20px;

    &--done {
      color: $text-muted;

      .note-card__todo-text {
        text-decoration: line-through;
      }
    }

    &--more {
      font-style: italic;
      color: $text-muted;
      font-size: $font-xs;
      padding-left: 18px;
    }
  }

  &__todo-dot {
    width: 6px;
    height: 6px;
    border-radius: $radius-full;
    background: $primary-light;
    flex-shrink: 0;
    margin-top: 7px;
    transition: background $tr;

    &--done {
      background: $success;
    }
  }

  &__todo-text {
    @include truncate;
    flex: 1;
    min-width: 0;
  }

  &__empty {
    font-size: $font-sm;
    color: $text-muted;
    font-style: italic;
  }

  &__footer {
    @include flex(row, center, space-between);
    padding: $spacing-sm $spacing-md;
    border-top: 1px solid $border;
    background: $surface-hover;
  }

  &__date {
    font-size: $font-xs;
    color: $text-muted;
  }

  &__actions {
    @include flex(row, center, flex-end, 4px);
  }

  &__delete-btn {
    color: $text-muted;
    border-color: transparent;

    &:hover:not(:disabled) {
      background: $danger-bg;
      color: $danger;
      border-color: $danger-light25;
    }
  }
}
</style>
