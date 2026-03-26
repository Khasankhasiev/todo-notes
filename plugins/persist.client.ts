export default defineNuxtPlugin(() => {
  const store = useNotesStore();
  store.load();
});
