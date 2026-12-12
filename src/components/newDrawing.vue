<script setup>
import { ref } from "vue";

const newAnimal = ref({
  name: "",
  species: "Dog",
  age: 0,
  adopted: false,
});

const emit = defineEmits(["add"]);

const error = ref("");

async function submit() {
  error.value = "";
  const response = await fetch("/api/animals", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(newAnimal.value),
  });
  const data = await response.json();
  if (!response.ok) {
    error.value = data.error;
  } else {
    emit("add");
    newAnimal.value = { name: "", species: "Dog", age: 0, adopted: false };
  }
}
</script>

<template>
  <form @submit.prevent="submit">
    <label>Name <input v-model="newAnimal.name" required /></label>

    <label>Species
      <select v-model="newAnimal.species">
        <option>Dog</option>
        <option>Cat</option>
        <option>Rabbit</option>
        <option>Guinea pig</option>
      </select>
    </label>

    <label>Age <input type="number" v-model.number="newAnimal.age" min="0" /></label>

    <label><input type="checkbox" v-model="newAnimal.adopted" /> Adopted</label>

    <button>Add</button>
    <p v-if="error" class="error">{{ error }}</p>
  </form>
</template>

<style scoped>
form {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-end;
  gap: 1rem;
  padding: 1.25rem;
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  box-shadow: var(--shadow);
}

label {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
  font-size: 0.9rem;
  font-weight: 600;
}

label:has(input[type="checkbox"]) {
  flex-direction: row;
  align-items: center;
  gap: 0.4rem;
  padding-bottom: 0.5rem;
}

label input,
label select {
  font-weight: normal;
}

input[type="number"] {
  width: 5rem;
}
</style>
