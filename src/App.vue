<script setup>
import { ref, computed } from "vue";
import AppHeader from "./components/AppHeader.vue";
import drawingCanvas from "./components/drawingCanvas.vue";
import newDrawing from "./components/newDrawing.vue";

const canvases = ref([]);
const loading = ref(false);
const error = ref("");
const search = ref("");

const filteredAnimals = computed(() => {
  return animals.value.filter((animal) =>
    animal.name.toLowerCase().includes(search.value.toLowerCase())
  );
});

async function loadCanvases() {
  loading.value = true;
  error.value = "";
  try {
    const response = await fetch("/api/drawingCanvases");
    if (!response.ok) {
      throw new Error("Request failed: " + response.status);
    }
    animals.value = await response.json();
  } catch (err) {
    error.value = "Couldn't load canvases. Please try again.";
    console.log(err);
  }
  loading.value = false;
}

loadCanvases();

<template>
  <AppHeader :shelter-name="shelterName" :total="animals.length" :adopted="adoptedCount" />
  <NewAnimalForm @add="loadAnimals" />

  <div class="toolbar">
    <input v-model="search" placeholder="Search by name" />
    <button @click="loadAnimals" :disabled="loading">Reload</button>
  </div>

  <p v-if="loading">Loading...</p>
  <p v-else-if="error" class="error">{{ error }}</p>
  <p v-else-if="animals.length === 0">No animals found.</p>
  <div v-else class="grid">
    <AnimalCard
      v-for="animal in filteredAnimals"
      :key="animal.id"
      :animal-data="animal"
      @toggle="toggleAdopted(animal)"
    />
  </div>
</template>

<style scoped>
.grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 1rem;
}
</style>
