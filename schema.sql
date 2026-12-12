DROP TABLE IF EXISTS artworks;

CREATE TABLE artworks (
  id INTEGER PRIMARY KEY,
  artistName TEXT NOT NULL,
  animalTopic TEXT NOT NULL,
  drawingData TEXT NOT NULL
);