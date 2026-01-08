const express = require("express");
const { pool, poolConnect } = require("../db");

const router = express.Router();

/**
 * CREATE category
 */
router.post("/", async (req, res) => {
  const { name, description } = req.body;

  if (!name) {
    return res.status(400).json({ message: "Category name is required" });
  }

  try {
    await poolConnect;

    await pool
      .request()
      .input("name", name)
      .input("description", description || "")
      .query(
        "INSERT INTO categories (name, description) VALUES (@name, @description)"
      );

    res.status(201).json({ message: "Category created successfully" });
  } catch (err) {
    console.error("CREATE CATEGORY ERROR:", err);
    res.status(500).json({ message: err.message });
  }
});

/**
 * READ categories (with search)
 */
router.get("/", async (req, res) => {
  const search = req.query.search || "";

  try {
    await poolConnect;

    const result = await pool.request().input("search", `%${search}%`).query(`
        SELECT *
        FROM categories
        WHERE name LIKE @search
        ORDER BY created_at DESC
      `);

    res.json(result.recordset);
  } catch (err) {
    console.error("GET CATEGORIES ERROR:", err);
    res.status(500).json({ message: err.message });
  }
});

/**
 * UPDATE category
 */
router.put("/:id", async (req, res) => {
  const { id } = req.params;
  const { name, description } = req.body;

  try {
    await poolConnect;

    await pool
      .request()
      .input("id", id)
      .input("name", name)
      .input("description", description || "").query(`
        UPDATE categories
        SET name = @name, description = @description
        WHERE id = @id
      `);

    res.json({ message: "Category updated successfully" });
  } catch (err) {
    console.error("UPDATE CATEGORY ERROR:", err);
    res.status(500).json({ message: err.message });
  }
});

/**
 * DELETE category
 */
router.delete("/:id", async (req, res) => {
  const { id } = req.params;

  try {
    await poolConnect;

    await pool
      .request()
      .input("id", id)
      .query("DELETE FROM categories WHERE id = @id");

    res.json({ message: "Category deleted successfully" });
  } catch (err) {
    console.error("DELETE CATEGORY ERROR:", err);
    res.status(500).json({ message: err.message });
  }
});

module.exports = router;
