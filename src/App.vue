<script setup>
import { ref, onMounted } from 'vue';

// All of the comments that were made by me to explain generated code were signed -Dylan

const GRID_COLUMNS = 24; // If I were writing this myself, I would define canvas size here in a very similar manner -Dylan
const GRID_ROWS = 16;
const TOTAL_PIXELS = GRID_COLUMNS * GRID_ROWS; 

/* I never considered predefined colors when thinking about my project- I guess I had
envisioned the player having an RGB graph to pick from. Maybe I could have used some kind of package to achieve that.
This is definitely a smarter approach for a small-scale prototype -Dylan*/
const colorMap = {
  '0': '#ffffff', // White / Eraser
  '1': '#1e1e1e', // Black
  '2': '#ef4444', // Red
  '3': '#3b82f6', // Blue
  '4': '#22c55e', // Green
  '5': '#eab308', // Yellow
  '6': '#f97316', // Orange
  '7': '#a855f7', // Purple
};

// --- FALLBACK SEED DATA (Matches your SQLite insert) ---
// The 'seed data' present for if the actual SQL data doesn't load. I wouldn't have included this, but instead an error. -Dylan
// You can tell the drawingData was my idea because it is so inefficient -Dylan
const SEED_DATA = [
  {
    id: 1,
    artistName: 'Dylan',
    animalTopic: 'cat',
    drawingData:
      '000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000',
  },
];

// --- STATE ---
// Having everything as a ref is the best way to go here because we will be updaying all of these things live -Dylan
const artworks = ref([]);
const canvasPixels = ref(Array(TOTAL_PIXELS).fill('0')); // An interesting way to populate the canvas with zeroes -Dylan
const selectedColor = ref('1');
const isDrawing = ref(false);

const artistName = ref('');
const animalTopic = ref('');
const editingId = ref(null);
const statusMessage = ref('');

// --- PIXEL PARSING ---
function parseDrawingData(drawingString) {
  if (!drawingString || drawingString.length !== TOTAL_PIXELS) {
    return Array(TOTAL_PIXELS).fill('#ffffff'); // Populating the entire canvas with a white base -Dylan
  }
  return drawingString.split('').map((char) => colorMap[char] || '#cccccc'); // mapping the 'color' or hex values to an actual hex instead of being compressed -Dylan
}

// --- DRAWING CONTROLS ---
function paintPixel(index) {
  canvasPixels.value[index] = selectedColor.value; // A very simple function, pulling the pixel index and setting to a predefined color -Dylan
}

// This function is basically saying when the pen hits the paper, start coloring pixels -Dylan
function startDrawing(index) {
  isDrawing.value = true;
  paintPixel(index);
}

// When the mouse enters the canvas and is clicking, draw -Dylan
function handleMouseEnter(index) {
  if (isDrawing.value) {
    paintPixel(index);
  }
}

// If we set isdrawing to false, no marks will be made by any other function -Dylan
function stopDrawing() {
  isDrawing.value = false;
}

function clearCanvas() {
  canvasPixels.value = Array(TOTAL_PIXELS).fill('0');
  editingId.value = null;
}

function loadIntoEditor(art) {
  // Loading the data for a canvas into the editing section -Dylan
  artistName.value = art.artistName;
  animalTopic.value = art.animalTopic;
  editingId.value = art.id;
  canvasPixels.value =
    art.drawingData && art.drawingData.length === TOTAL_PIXELS // The art has to be the canvas dimensions -Dylan
      ? art.drawingData.split('')
      : Array(TOTAL_PIXELS).fill('0');
  statusMessage.value = `Editing "${art.animalTopic}" by ${art.artistName}`;
}

// --- DATA LOADING & SAVING ---
async function loadArtworks() {
  try {
    const response = await fetch('/api/artworks'); // Very similar to the loadanimals function from the example -Dylan
    if (!response.ok) throw new Error('API not reachable');
    const data = await response.json();
    artworks.value = data.map((art) => ({
      ...art,
      pixels: parseDrawingData(art.drawingData), // Looking at the raw drawingdata and sending it to be interpreted -Dylan
    }));
  } catch {
    // Fallback to local seed data if backend isn't running yet
    artworks.value = SEED_DATA.map((art) => ({
      ...art,
      pixels: parseDrawingData(art.drawingData),
    }));
  }
}

async function saveArtwork() {
  const name = artistName.value.trim() || 'Anonymous';
  const topic = animalTopic.value.trim() || 'Untitled';
  const drawingData = canvasPixels.value.join('');

  // JSON Payload like in the example projects -Dylan
  const payload = {
    artistName: name,
    animalTopic: topic,
    drawingData,
  };

  try {
    const url = editingId.value
      ? `/api/artworks/${editingId.value}`
      : '/api/artworks';
    const method = editingId.value ? 'PUT' : 'POST';

    const response = await fetch(url, {
      method,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    });

    if (!response.ok) throw new Error('Backend save failed');
    await loadArtworks();
    statusMessage.value = 'Saved to SQLite database!';
  } catch {
    // Update local state immediately even without a backend server
    if (editingId.value) {
      const index = artworks.value.findIndex((a) => a.id === editingId.value);
      if (index !== -1) {
        artworks.value[index] = {
          ...artworks.value[index],
          ...payload,
          pixels: parseDrawingData(drawingData),
        };
      }
    } else {
      artworks.value.unshift({
        id: Date.now(),
        ...payload,
        pixels: parseDrawingData(drawingData),
      });
    }
    statusMessage.value = 'Saved locally (connect backend API to persist to SQLite).';
  }

  editingId.value = null;
}

onMounted(() => {
  loadArtworks();
});
</script>

<template>
  <div class="app-container" @mouseup="stopDrawing" @mouseleave="stopDrawing">
    <header>
      <h1>Pixel Animal Studio</h1>
    </header>

    <div class="workspace">
      <!-- LEFT: EDITOR SECTION -->
      <section class="editor-panel">
        <h2>{{ editingId ? 'Edit Artwork' : 'Draw New Artwork' }}</h2>

        <div class="form-row">
          <input v-model="artistName" placeholder="Artist Name (e.g., Dylan)" />
          <input v-model="animalTopic" placeholder="Animal Topic (e.g., cat)" />
        </div>

        <!-- Color Palette -->
        <div class="toolbar">
          <button
            v-for="(hex, key) in colorMap"
            :key="key"
            class="swatch"
            :class="{ active: selectedColor === key }"
            :style="{ backgroundColor: hex }"
            @click="selectedColor = key"
            :title="key === '0' ? 'Eraser (White)' : `Color ${key}`"
          ></button>
          <button class="btn-secondary" @click="selectedColor = '0'">Eraser</button>
          <button class="btn-secondary" @click="clearCanvas">Clear</button>
        </div>

        <!-- Drawing Grid -->
        <div
          class="pixel-grid editor-grid"
          :style="{ gridTemplateColumns: `repeat(${GRID_COLUMNS}, 20px)` }"
          @dragstart.prevent
        >
          <div
            v-for="(colorKey, index) in canvasPixels"
            :key="index"
            class="pixel editor-pixel"
            :style="{ backgroundColor: colorMap[colorKey] }"
            @mousedown="startDrawing(index)"
            @mouseenter="handleMouseEnter(index)"
          ></div>
        </div>

        <div class="actions">
          <button class="btn-primary" @click="saveArtwork">
            {{ editingId ? 'Update Drawing' : 'Save Drawing' }}
          </button>
          <span v-if="statusMessage" class="status">{{ statusMessage }}</span>
        </div>
      </section>

      <!-- RIGHT: GALLERY SECTION -->
      <section class="gallery-panel">
        <h2>Saved Artworks ({{ artworks.length }})</h2>

        <div class="gallery-list">
          <div v-for="art in artworks" :key="art.id" class="artwork-card">
            <div class="card-header">
              <div>
                <strong>{{ art.animalTopic }}</strong>
                <span class="artist"> by {{ art.artistName }}</span>
              </div>
              <button class="btn-small" @click="loadIntoEditor(art)">Edit</button>
            </div>

            <div
              class="pixel-grid"
              :style="{ gridTemplateColumns: `repeat(${GRID_COLUMNS}, 12px)` }"
            >
              <div
                v-for="(color, index) in art.pixels"
                :key="index"
                class="pixel gallery-pixel"
                :style="{ backgroundColor: color }"
              ></div>
            </div>
          </div>
        </div>
      </section>
    </div>
  </div>
</template>

<style scoped>
.app-container {
  font-family: system-ui, -apple-system, sans-serif;
  max-width: 1100px;
  margin: 0 auto;
  padding: 24px;
  color: #1f2937;
}

header h1 {
  margin-bottom: 24px;
  font-size: 1.8rem;
}

.workspace {
  display: flex;
  flex-wrap: wrap;
  gap: 40px;
  align-items: flex-start;
}

.editor-panel,
.gallery-panel {
  background: #f9fafb;
  border: 1px solid #e5e7eb;
  border-radius: 10px;
  padding: 20px;
}

.form-row {
  display: flex;
  gap: 10px;
  margin-bottom: 14px;
}

input {
  padding: 8px 12px;
  border: 1px solid #d1d5db;
  border-radius: 6px;
  font-size: 0.95rem;
}

.toolbar {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-bottom: 14px;
  align-items: center;
}

.swatch {
  width: 28px;
  height: 28px;
  border: 2px solid #9ca3af;
  border-radius: 4px;
  cursor: pointer;
}

.swatch.active {
  border-color: #000;
  transform: scale(1.15);
}

.pixel-grid {
  display: grid;
  border: 2px solid #374151;
  width: fit-content;
  background: #fff;
  user-select: none;
}

.editor-pixel {
  width: 20px;
  height: 20px;
  box-shadow: inset 0 0 0 0.5px rgba(0, 0, 0, 0.1);
  cursor: crosshair;
}

.gallery-pixel {
  width: 12px;
  height: 12px;
}

.actions {
  margin-top: 16px;
  display: flex;
  align-items: center;
  gap: 12px;
}

button {
  cursor: pointer;
  border-radius: 6px;
  font-weight: 500;
}

.btn-primary {
  background: #2563eb;
  color: white;
  border: none;
  padding: 10px 18px;
}

.btn-primary:hover {
  background: #1d4ed8;
}

.btn-secondary {
  background: #e5e7eb;
  border: 1px solid #d1d5db;
  padding: 6px 12px;
}

.btn-small {
  background: #fff;
  border: 1px solid #d1d5db;
  padding: 4px 10px;
  font-size: 0.85rem;
}

.status {
  font-size: 0.85rem;
  color: #059669;
}

.gallery-list {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.artwork-card {
  background: #fff;
  border: 1px solid #e5e7eb;
  border-radius: 8px;
  padding: 12px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 8px;
}

.artist {
  color: #6b7280;
  font-size: 0.9rem;
}
</style>