const express = require("express");
const router = express.Router();
const { pool, sql, poolConnect } = require("../db");
const { body, validationResult } = require("express-validator");

    // GET all products with pagination, search, and sorting
    router.get("/", async (req, res) => {
    await poolConnect;
    const { search, sortField, sortOrder, page = 1, limit = 10 } = req.query;

    try {
        const offset = (parseInt(page) - 1) * parseInt(limit);

        let baseQuery = "FROM PRODUCTS";
        let whereClause = "";
        const queryParams = [];

        if (search) {
        whereClause = " WHERE PRODUCTNAME LIKE @search";
        queryParams.push({ name: "search", type: sql.NVarChar, value: `%${search}%` });
        }

        // ✅ Always include ORDER BY when using OFFSET FETCH
        let orderClause = " ORDER BY PRODUCTID";
        if (
        sortField &&
        (sortField === "PRICE" || sortField === "STOCK") &&
        (sortOrder === "asc" || sortOrder === "desc")
        ) {
        orderClause = ` ORDER BY ${sortField} ${sortOrder.toUpperCase()}`;
        }

        const fullQuery = `
        SELECT * ${baseQuery}
        ${whereClause}
        ${orderClause}
        OFFSET ${offset} ROWS FETCH NEXT ${limit} ROWS ONLY
        `;

        const request = pool.request();
        queryParams.forEach(p => request.input(p.name, p.type, p.value));
        const result = await request.query(fullQuery);

        const countQuery = `
        SELECT COUNT(*) as total ${baseQuery}
        ${whereClause}
        `;
        const countRequest = pool.request();
        queryParams.forEach(p => countRequest.input(p.name, p.type, p.value));
        const countResult = await countRequest.query(countQuery);

        const totalCount = countResult.recordset[0].total;
        const totalPages = Math.ceil(totalCount / parseInt(limit));

        res.json({
        products: result.recordset,
        totalPages: totalPages,
        totalCount: totalCount,
        });
    } catch (err) {
        console.error("❌ GET /products error:", err.message);
        res.status(500).json({ error: err.message });
    }
    });

    // GET product by ID
    router.get('/:id', async (req, res) => {
    await poolConnect;
    try {
        const result = await pool
        .request()
        .input('id', sql.Int, req.params.id)
        .query('SELECT * FROM PRODUCTS WHERE PRODUCTID = @id');

        if (result.recordset.length === 0) {
        return res.status(404).json({ message: 'Product not found' });
        }

        res.json(result.recordset[0]);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
    });

    // POST new product
    router.post(
    "/",
    [
        body("PRODUCTNAME").notEmpty(),
        body("PRICE").isFloat({ gt: 0 }),
        body("STOCK").isInt({ gt: 0 }),
    ],
    async (req, res) => {
        await poolConnect;
        const errors = validationResult(req);
        if (!errors.isEmpty())
        return res.status(400).json({ errors: errors.array() });

        const { PRODUCTNAME, PRICE, STOCK } = req.body;

        try {
        const result = await pool
            .request()
            .input("PRODUCTNAME", sql.NVarChar(100), PRODUCTNAME)
            .input("PRICE", sql.Decimal(10, 2), PRICE)
            .input("STOCK", sql.Int, STOCK).query(`
                        INSERT INTO PRODUCTS (PRODUCTNAME, PRICE, STOCK)
                        OUTPUT INSERTED.*
                        VALUES (@PRODUCTNAME, @PRICE, @STOCK)
                    `);

        res.status(201).json(result.recordset[0]); // return full product to Flutter
        } catch (err) {
        res.status(500).json({ error: err.message });
        }
    }
    );

    // PUT update product
    router.put(
    "/:id",
    [
        body("PRODUCTNAME").notEmpty(),
        body("PRICE").isFloat({ gt: 0 }),
        body("STOCK").isInt({ min: 0 }),
    ],
    async (req, res) => {
        await poolConnect;
        const errors = validationResult(req);
        if (!errors.isEmpty())
        return res.status(400).json({ errors: errors.array() });

        const { PRODUCTNAME, PRICE, STOCK } = req.body;
        const id = req.params.id;

        try {
        const result = await pool
            .request()
            .input("PRODUCTID", sql.Int, id)
            .input("PRODUCTNAME", sql.NVarChar(100), PRODUCTNAME)
            .input("PRICE", sql.Decimal(10, 2), PRICE)
            .input("STOCK", sql.Int, STOCK)
            .query(
            `UPDATE PRODUCTS SET PRODUCTNAME = @PRODUCTNAME, PRICE = @PRICE, STOCK = @STOCK
                    WHERE PRODUCTID = @PRODUCTID`
            );

        if (result.rowsAffected[0] === 0) {
            return res.status(404).json({ message: "Product not found" });
        }

        res.json({ message: "Product updated" });
        } catch (err) {
        res.status(500).json({ error: err.message });
        }
    }
    );

    // DELETE product by ID
    router.delete("/:id", async (req, res) => {
    await poolConnect;
    try {
        const result = await pool
        .request()
        .input("id", sql.Int, req.params.id)
        .query("DELETE FROM PRODUCTS WHERE PRODUCTID = @id");

        if (result.rowsAffected[0] === 0) {
        return res.status(404).json({ message: "Product not found" });
        }

        res.json({ message: "Product deleted" });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
    });

module.exports = router;
