DROP TABLE IF EXISTS drawings;

CREATE TABLE drawings (
  id INTEGER PRIMARY KEY,
  artistName TEXT NOT NULL,
  animalTopic TEXT NOT NULL,
  drawingData TEXT NOT NULL,
);