const express = require("express");
const { pool, poolConnect } = require("../db");

const router = express.Router();

/**
 * CREATE product
 */
router.post("/", async (req, res) => {
  const { name, description, price, category_id, image_url } = req.body;

  if (!name || !price || !category_id) {
    return res.status(400).json({ message: "Missing required fields" });
  }

  try {
    await poolConnect;

    await pool
      .request()
      .input("name", name)
      .input("description", description || "")
      .input("price", price)
      .input("category_id", category_id)
      .input("image_url", image_url || "").query(`
        INSERT INTO products (name, description, price, category_id, image_url)
        VALUES (@name, @description, @price, @category_id, @image_url)
      `);

    res.status(201).json({ message: "Product created successfully" });
  } catch (err) {
    console.error("CREATE PRODUCT ERROR:", err);
    res.status(500).json({ message: err.message });
  }
});

/**
 * GET products (pagination + search + sort + category)
 */
router.get("/", async (req, res) => {
  const page = parseInt(req.query.page) || 1;
  const limit = parseInt(req.query.limit) || 20;
  const search = req.query.search || "";
  const categoryId = req.query.category_id;
  const sortBy = req.query.sort_by || "name"; // name | price
  const order = sortBy === "price" ? "ASC" : "ASC";

  const offset = (page - 1) * limit;

  try {
    await poolConnect;

    let where = `WHERE p.name LIKE @search`;
    if (categoryId) {
      where += ` AND p.category_id = @category_id`;
    }

    const query = `
      SELECT p.*, c.name AS category_name
      FROM products p
      JOIN categories c ON p.category_id = c.id
      ${where}
      ORDER BY p.${sortBy}
      OFFSET @offset ROWS
      FETCH NEXT @limit ROWS ONLY
    `;

    const request = pool
      .request()
      .input("search", `%${search}%`)
      .input("offset", offset)
      .input("limit", limit);

    if (categoryId) {
      request.input("category_id", categoryId);
    }

    const result = await request.query(query);

    res.json(result.recordset);
  } catch (err) {
    console.error("GET PRODUCTS ERROR:", err);
    res.status(500).json({ message: err.message });
  }
});

/**
 * UPDATE product
 */
router.put("/:id", async (req, res) => {
  const { id } = req.params;
  const { name, description, price, image_url } = req.body;

  try {
    await poolConnect;

    await pool
      .request()
      .input("id", id)
      .input("name", name)
      .input("description", description || "")
      .input("price", price)
      .input("image_url", image_url || "").query(`
        UPDATE products
        SET name=@name, description=@description, price=@price, image_url=@image_url
        WHERE id=@id
      `);

    res.json({ message: "Product updated successfully" });
  } catch (err) {
    console.error("UPDATE PRODUCT ERROR:", err);
    res.status(500).json({ message: err.message });
  }
});

/**
 * DELETE product
 */
router.delete("/:id", async (req, res) => {
  const { id } = req.params;

  try {
    await poolConnect;

    await pool
      .request()
      .input("id", id)
      .query("DELETE FROM products WHERE id=@id");

    res.json({ message: "Product deleted successfully" });
  } catch (err) {
    console.error("DELETE PRODUCT ERROR:", err);
    res.status(500).json({ message: err.message });
  }
});

module.exports = router;
