<script setup lang="ts">
definePageMeta({ title: "Мои заметки" });

const notesStore = useNotesStore();
const router = useRouter();

const deleteTargetId = ref<string | null>(null);
const showDeleteModal = ref(false);

function openDeleteModal(id: string) {
  deleteTargetId.value = id;
  showDeleteModal.value = true;
}

function confirmDelete() {
  if (deleteTargetId.value) {
    notesStore.deleteNote(deleteTargetId.value);
  }
  showDeleteModal.value = false;
  deleteTargetId.value = null;
}

function cancelDelete() {
  showDeleteModal.value = false;
  deleteTargetId.value = null;
}

function goToEdit(id: string) {
  router.push(`/notes/${id}`);
}

function goToNew() {
  router.push("/notes/new");
}

const isEmpty = computed(() => notesStore.notes.length === 0);
</script>

<template>
  <div class="home-page">
    <AppHeader>
      <button class="btn btn--primary" @click="goToNew">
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
        Новая заметка
      </button>
    </AppHeader>

    <main class="home-page__main container">
      <div class="home-page__heading">
        <div>
          <h1 class="home-page__title">Мои заметки</h1>
          <p v-if="!isEmpty" class="home-page__subtitle">
            {{ notesStore.notes.length }}
            {{
              notesStore.notes.length === 1
                ? "заметка"
                : notesStore.notes.length < 5
                  ? "заметки"
                  : "заметок"
            }}
          </p>
        </div>
      </div>

      <div v-if="!isEmpty" class="notes-grid">
        <NoteCard
          v-for="note in notesStore.notes"
          :key="note.id"
          :note="note"
          @edit="goToEdit"
          @delete="openDeleteModal"
        />
      </div>

      <div v-else class="empty-state">
        <div class="empty-state__icon">
          <svg
            width="32"
            height="32"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="1.5"
            stroke-linecap="round"
            stroke-linejoin="round"
          >
            <path
              d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"
            />
            <polyline points="14 2 14 8 20 8" />
            <line x1="16" y1="13" x2="8" y2="13" />
            <line x1="16" y1="17" x2="8" y2="17" />
          </svg>
        </div>
        <h2 class="empty-state__title">Нет заметок</h2>
        <p class="empty-state__subtitle">
          Создайте первую заметку, чтобы начать работу
        </p>
        <button
          class="btn btn--primary"
          style="margin-top: 8px"
          @click="goToNew"
        >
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
          Создать заметку
        </button>
      </div>
    </main>

    <ConfirmModal
      :is-open="showDeleteModal"
      title="Удалить заметку?"
      message="Это действие нельзя отменить. Заметка и все её задачи будут удалены безвозвратно."
      confirm-text="Удалить"
      cancel-text="Отмена"
      variant="danger"
      @confirm="confirmDelete"
      @cancel="cancelDelete"
    />
  </div>
</template>

<style lang="scss" scoped>
.home-page {
  min-height: 100vh;
  @include flex(column, stretch, flex-start);

  &__main {
    flex: 1;
    padding-top: $spacing-xl;
    padding-bottom: $spacing-3xl;
  }

  &__heading {
    @include flex(row, flex-end, space-between);
    margin-bottom: $spacing-xl;
    gap: $spacing-md;

    @include mobile {
      flex-direction: column;
      align-items: flex-start;
    }
  }

  &__title {
    font-size: $font-3xl;
    font-weight: 700;
    color: $text;
    line-height: 1.2;

    @include tablet {
      font-size: $font-2xl;
    }
  }

  &__subtitle {
    font-size: $font-sm;
    color: $text-muted;
    margin-top: 4px;
  }
}

.notes-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: $spacing-lg;

  @include tablet {
    grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
    gap: $spacing-md;
  }

  @include mobile {
    grid-template-columns: 1fr;
  }
}
</style>
