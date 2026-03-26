<script setup lang="ts">
import type { Note, TodoItem } from "~/types";

definePageMeta({ title: "Редактирование заметки" });

const route = useRoute();
const router = useRouter();
const notesStore = useNotesStore();

function generateId(): string {
  return `${Date.now()}-${Math.random().toString(36).slice(2, 9)}`;
}

function deepClone<T>(val: T): T {
  return JSON.parse(JSON.stringify(val));
}

const isNew = computed(() => route.params.id === "new");

const editingNote = ref<Note>({
  id: "",
  title: "",
  todos: [],
  createdAt: "",
  updatedAt: "",
});

const history = ref<Note[]>([]);
const historyIndex = ref(-1);
const isRestoring = ref(false);

let debounceTimer: ReturnType<typeof setTimeout> | null = null;

function pushHistory() {
  if (isRestoring.value) return;
  if (debounceTimer) clearTimeout(debounceTimer);
  history.value = history.value.slice(0, historyIndex.value + 1);
  history.value.push(deepClone(editingNote.value));
  historyIndex.value = history.value.length - 1;
}

function debouncedPushHistory(ms = 600) {
  if (isRestoring.value) return;
  if (debounceTimer) clearTimeout(debounceTimer);
  debounceTimer = setTimeout(() => {
    history.value = history.value.slice(0, historyIndex.value + 1);
    history.value.push(deepClone(editingNote.value));
    historyIndex.value = history.value.length - 1;
  }, ms);
}

function undo() {
  if (historyIndex.value <= 0) return;
  isRestoring.value = true;
  historyIndex.value--;
  editingNote.value = deepClone(history.value[historyIndex.value]);
  nextTick(() => {
    isRestoring.value = false;
  });
}

function redo() {
  if (historyIndex.value >= history.value.length - 1) return;
  isRestoring.value = true;
  historyIndex.value++;
  editingNote.value = deepClone(history.value[historyIndex.value]);
  nextTick(() => {
    isRestoring.value = false;
  });
}

const canUndo = computed(() => historyIndex.value > 0);
const canRedo = computed(() => historyIndex.value < history.value.length - 1);

function onKeydown(e: KeyboardEvent) {
  const ctrl = e.ctrlKey || e.metaKey;
  if (!ctrl) return;
  const key = e.key.toLowerCase();
  if (key === "z" && !e.shiftKey) {
    e.preventDefault();
    undo();
  }
  if (key === "y" || (key === "z" && e.shiftKey)) {
    e.preventDefault();
    redo();
  }
  if (key === "s") {
    e.preventDefault();
    save();
  }
}

onMounted(() => {
  document.addEventListener("keydown", onKeydown);

  if (isNew.value) {
    editingNote.value = {
      id: generateId(),
      title: "",
      todos: [],
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    };
  } else {
    const stored = notesStore.getNoteById(route.params.id as string);
    if (!stored) {
      router.push("/");
      return;
    }
    editingNote.value = deepClone(stored);
  }

  history.value = [deepClone(editingNote.value)];
  historyIndex.value = 0;
});

onUnmounted(() => {
  document.removeEventListener("keydown", onKeydown);
  if (debounceTimer) clearTimeout(debounceTimer);
});

function onTitleInput(e: Event) {
  editingNote.value.title = (e.target as HTMLInputElement).value;
  debouncedPushHistory();
}

const todoRefs = ref<Record<string, { focus: () => void }>>({});

function addTodo() {
  const todo: TodoItem = { id: generateId(), text: "", completed: false };
  editingNote.value.todos.push(todo);
  pushHistory();
  nextTick(() => todoRefs.value[todo.id]?.focus());
}

function addTodoAfter(afterId: string) {
  const idx = editingNote.value.todos.findIndex((t) => t.id === afterId);
  const todo: TodoItem = { id: generateId(), text: "", completed: false };
  editingNote.value.todos.splice(idx + 1, 0, todo);
  pushHistory();
  nextTick(() => todoRefs.value[todo.id]?.focus());
}

function deleteTodo(id: string) {
  editingNote.value.todos = editingNote.value.todos.filter((t) => t.id !== id);
  pushHistory();
}

function toggleTodo(id: string) {
  const todo = editingNote.value.todos.find((t) => t.id === id);
  if (todo) todo.completed = !todo.completed;
  pushHistory();
}

function updateTodoText(id: string, text: string) {
  const todo = editingNote.value.todos.find((t) => t.id === id);
  if (todo) todo.text = text;
  debouncedPushHistory();
}

const hasChanges = computed(() => {
  if (isNew.value) {
    return (
      editingNote.value.title.trim() !== "" ||
      editingNote.value.todos.length > 0
    );
  }
  const original = notesStore.getNoteById(editingNote.value.id);
  if (!original) return false;
  return (
    JSON.stringify({ title: original.title, todos: original.todos }) !==
    JSON.stringify({
      title: editingNote.value.title,
      todos: editingNote.value.todos,
    })
  );
});

function save() {
  if (debounceTimer) {
    clearTimeout(debounceTimer);
    pushHistory();
  }
  if (isNew.value) {
    notesStore.addNote(deepClone(editingNote.value));
  } else {
    notesStore.updateNote(deepClone(editingNote.value));
  }
  router.push("/");
}

const showCancelModal = ref(false);

function tryCancel() {
  if (hasChanges.value) {
    showCancelModal.value = true;
  } else {
    router.push("/");
  }
}

function confirmCancel() {
  showCancelModal.value = false;
  router.push("/");
}

const showDeleteModal = ref(false);

function confirmDelete() {
  if (!isNew.value) notesStore.deleteNote(editingNote.value.id);
  showDeleteModal.value = false;
  router.push("/");
}

const totalTodos = computed(() => editingNote.value.todos.length);
const completedTodos = computed(
  () => editingNote.value.todos.filter((t) => t.completed).length,
);
</script>

<template>
  <div class="edit-page">
    <AppHeader :show-back="true">
      <div class="edit-page__header-actions">
        <div class="edit-page__history-btns">
          <button
            class="btn btn--ghost btn--icon"
            :disabled="!canUndo"
            data-tooltip="Отменить (Ctrl+Z)"
            @click="undo"
          >
            <svg
              width="16"
              height="16"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              stroke-width="2"
              stroke-linecap="round"
              stroke-linejoin="round"
            >
              <polyline points="1 4 1 10 7 10" />
              <path d="M3.51 15a9 9 0 1 0 .49-3.01" />
            </svg>
          </button>
        </div>

        <div class="edit-page__divider" />

        <button
          v-if="!isNew"
          class="btn btn--ghost edit-page__delete-btn"
          @click="showDeleteModal = true"
        >
          <svg
            width="16"
            height="16"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="2"
            stroke-linecap="round"
            stroke-linejoin="round"
          >
            <polyline points="3 6 5 6 21 6" />
            <path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6" />
            <path d="M10 11v6M14 11v6" />
            <path d="M9 6V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2" />
          </svg>
          <span class="edit-page__btn-label">Удалить</span>
        </button>

        <button class="btn btn--ghost" @click="tryCancel">
          <svg
            width="16"
            height="16"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="2"
            stroke-linecap="round"
            stroke-linejoin="round"
          >
            <line x1="18" y1="6" x2="6" y2="18" />
            <line x1="6" y1="6" x2="18" y2="18" />
          </svg>
          <span class="edit-page__btn-label">Отмена</span>
        </button>

        <button class="btn btn--primary" @click="save">
          <svg
            width="16"
            height="16"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="2"
            stroke-linecap="round"
            stroke-linejoin="round"
          >
            <path
              d="M19 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11l5 5v11a2 2 0 0 1-2 2z"
            />
            <polyline points="17 21 17 13 7 13 7 21" />
            <polyline points="7 3 7 8 15 8" />
          </svg>
          <span class="edit-page__btn-label">Сохранить</span>
        </button>
      </div>
    </AppHeader>

    <main class="edit-page__main container">
      <div class="edit-page__card">
        <div class="edit-page__title-section">
          <label class="edit-page__label" for="note-title"
            >Название заметки</label
          >
          <input
            id="note-title"
            class="input input--title"
            type="text"
            placeholder="Введите название..."
            :value="editingNote.title"
            @input="onTitleInput"
          />
        </div>

        <hr class="divider" />

        <div class="edit-page__todos-section">
          <div class="edit-page__todos-header">
            <div>
              <span class="edit-page__label">Список задач</span>
              <span
                v-if="totalTodos > 0"
                class="badge badge--muted"
                style="margin-left: 8px"
              >
                {{ completedTodos }}/{{ totalTodos }}
              </span>
            </div>
            <div class="edit-page__shortcuts">
              <kbd>Ctrl+Z</kbd> <span>Отменить</span> <kbd>Ctrl+Y</kbd>
              <span>Повторить</span> <kbd>Enter</kbd> <span>Новая задача</span>
            </div>
          </div>

          <div class="edit-page__todos">
            <TransitionGroup
              name="todo-list"
              tag="div"
              class="edit-page__todos-list"
            >
              <TodoItem
                v-for="(todo, index) in editingNote.todos"
                :key="todo.id"
                :ref="
                  (el) => {
                    if (el) todoRefs[todo.id] = el as any;
                  }
                "
                :todo="todo"
                :index="index"
                @toggle="toggleTodo"
                @update-text="updateTodoText"
                @delete="deleteTodo"
                @add-after="addTodoAfter"
              />
            </TransitionGroup>

            <button class="edit-page__add-todo" @click="addTodo">
              <svg
                width="16"
                height="16"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="2.5"
                stroke-linecap="round"
                stroke-linejoin="round"
              >
                <line x1="12" y1="5" x2="12" y2="19" />
                <line x1="5" y1="12" x2="19" y2="12" />
              </svg>
              Добавить задачу
            </button>
          </div>
        </div>

        <div v-if="totalTodos > 0" class="edit-page__footer">
          <div class="edit-page__progress">
            <span class="edit-page__progress-label"
              >Прогресс: {{ completedTodos }} из {{ totalTodos }}</span
            >
            <div class="edit-page__progress-bar">
              <div
                class="edit-page__progress-fill"
                :style="{
                  width: `${Math.round((completedTodos / totalTodos) * 100)}%`,
                }"
              />
            </div>
            <span class="edit-page__progress-pct">
              {{ Math.round((completedTodos / totalTodos) * 100) }}%
            </span>
          </div>
        </div>
      </div>
    </main>

    <ConfirmModal
      :is-open="showCancelModal"
      title="Отменить изменения?"
      message="Все несохранённые изменения будут потеряны."
      confirm-text="Да, отменить"
      cancel-text="Продолжить редактирование"
      variant="danger"
      @confirm="confirmCancel"
      @cancel="showCancelModal = false"
    />

    <ConfirmModal
      :is-open="showDeleteModal"
      title="Удалить заметку?"
      message="Это действие нельзя отменить. Заметка и все её задачи будут удалены безвозвратно."
      confirm-text="Удалить"
      cancel-text="Отмена"
      variant="danger"
      @confirm="confirmDelete"
      @cancel="showDeleteModal = false"
    />
  </div>
</template>

<style lang="scss" scoped>
.edit-page {
  min-height: 100vh;
  @include flex(column, stretch, flex-start);

  &__main {
    flex: 1;
    padding-top: $spacing-xl;
    padding-bottom: $spacing-3xl;
  }

  &__header-actions {
    @include flex(row, center, flex-end, $spacing-sm);
  }

  &__history-btns {
    @include flex(row, center, flex-start, 4px);
  }

  &__divider {
    width: 1px;
    height: 24px;
    background: $border;
    border: none;
  }

  &__delete-btn {
    color: $text-muted;

    &:hover:not(:disabled) {
      background: $danger-bg;
      color: $danger;
      border-color: $danger-light25;
    }
  }

  &__btn-label {
    @include mobile {
      display: none;
    }
  }

  &__card {
    @include card;
    overflow: hidden;
  }

  &__title-section {
    padding: $spacing-xl $spacing-xl $spacing-lg;
  }

  &__todos-section {
    padding: $spacing-lg $spacing-xl;
  }

  &__label {
    display: block;
    font-size: $font-sm;
    font-weight: 600;
    color: $text-secondary;
    text-transform: uppercase;
    letter-spacing: 0.05em;
    margin-bottom: $spacing-sm;
  }

  &__todos-header {
    @include flex(row, center, space-between);
    margin-bottom: $spacing-md;
    flex-wrap: wrap;
    gap: $spacing-sm;
  }

  &__shortcuts {
    @include flex(row, center, flex-end, $spacing-xs);
    font-size: $font-xs;
    color: $text-muted;

    @include tablet {
      display: none;
    }
  }

  &__todos {
    @include flex(column, stretch, flex-start, 4px);
  }

  &__todos-list {
    @include flex(column, stretch, flex-start, 4px);
  }

  &__add-todo {
    @include btn-reset;
    @include flex(row, center, flex-start, $spacing-sm);
    @include focus-ring;

    padding: $spacing-sm $spacing-md;
    color: $primary;
    font-size: $font-sm;
    font-weight: 500;
    border-radius: $radius-md;
    transition:
      background $tr,
      color $tr;
    margin-top: $spacing-xs;
    width: 100%;

    &:hover {
      background: $primary-bg;
    }
  }

  &__footer {
    padding: $spacing-md $spacing-xl;
    border-top: 1px solid $border;
    background: $surface-hover;
  }

  &__progress {
    @include flex(row, center, flex-start, $spacing-sm);
    gap: $spacing-sm;
  }

  &__progress-label {
    font-size: $font-sm;
    color: $text-secondary;
    white-space: nowrap;
    min-width: 160px;

    @include mobile {
      min-width: unset;
    }
  }

  &__progress-bar {
    flex: 1;
    height: 6px;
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

  &__progress-pct {
    font-size: $font-sm;
    font-weight: 600;
    color: $primary;
    white-space: nowrap;
    min-width: 36px;
    text-align: right;
  }
}

.todo-list-enter-active,
.todo-list-leave-active {
  transition:
    opacity 0.2s ease,
    transform 0.2s ease;
}

.todo-list-enter-from {
  opacity: 0;
  transform: translateX(-12px);
}

.todo-list-leave-to {
  opacity: 0;
  transform: translateX(12px);
}

.todo-list-move {
  transition: transform 0.2s ease;
}
</style>
