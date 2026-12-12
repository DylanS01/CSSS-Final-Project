import { readFileSync } from "node:fs";
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync("drawings.db");

const schema = readFileSync("schema.sql", "utf8");
db.exec(schema);

const insert = db.prepare(
  "INSERT INTO drawings (artistName, animalTopic, drawingData) VALUES (?, ?, ?)"
);

insert.run("Dylan",
  "cat",
  "");

console.log("Seeded drawing database.");