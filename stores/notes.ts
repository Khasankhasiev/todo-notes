import { defineStore } from "pinia";
import { ref, watch } from "vue";
import type { Note } from "../types";

const STORAGE_KEY = "nuxt-notes-app";
const isClient = typeof window !== "undefined";

export const useNotesStore = defineStore("notes", () => {
  const notes = ref<Note[]>([]);

  function load() {
    if (!isClient) return;
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (raw) notes.value = JSON.parse(raw) as Note[];
    } catch {}
  }

  function save() {
    if (!isClient) return;
    localStorage.setItem(STORAGE_KEY, JSON.stringify(notes.value));
  }

  watch(notes, save, { deep: true });

  function getNoteById(id: string): Note | undefined {
    return notes.value.find((n: Note) => n.id === id);
  }

  function addNote(note: Note): void {
    notes.value.unshift({
      ...note,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    });
  }

  function updateNote(updated: Note): void {
    const idx = notes.value.findIndex((n: Note) => n.id === updated.id);
    if (idx !== -1) {
      notes.value[idx] = { ...updated, updatedAt: new Date().toISOString() };
    }
  }

  function deleteNote(id: string): void {
    notes.value = notes.value.filter((n: Note) => n.id !== id);
  }

  return { notes, load, getNoteById, addNote, updateNote, deleteNote };
});
