const express = require("express");
const bcrypt = require("bcrypt");
const jwt = require("jsonwebtoken");
const { pool, poolConnect } = require("../db");
const sendMail = require("../utils/mailer");

const router = express.Router();

router.post("/signup", async (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ message: "Missing fields" });
  }

  try {
    await poolConnect;

    const check = await pool
      .request()
      .input("email", email)
      .query("SELECT id FROM users WHERE email = @email");

    if (check.recordset.length > 0) {
      return res.status(400).json({ message: "Email already exists" });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    await pool
      .request()
      .input("email", email)
      .input("password", hashedPassword)
      .query("INSERT INTO users (email, password) VALUES (@email, @password)");

    res.status(201).json({ message: "User registered successfully" });
  } catch (err) {
    console.error("SIGNUP ERROR:", err);
    res.status(500).json({ message: err.message });
  }
});

router.post("/login", async (req, res) => {
  const { email, password } = req.body;

  if (!email || !password)
    return res.status(400).json({ message: "Missing fields" });

  try {
    await poolConnect;

    const result = await pool
      .request()
      .input("email", email)
      .query("SELECT * FROM users WHERE email = @email");

    if (result.recordset.length === 0)
      return res.status(401).json({ message: "Invalid credentials" });

    const user = result.recordset[0];
    const isMatch = await bcrypt.compare(password, user.password);

    if (!isMatch)
      return res.status(401).json({ message: "Invalid credentials" });

    const token = jwt.sign({ userId: user.id }, process.env.JWT_SECRET, {
      expiresIn: process.env.JWT_EXPIRES_IN,
    });

    res.json({ token });
  } catch (err) {
    console.error("SIGNUP ERROR:", err);
    res.status(500).json({ message: err.message });
  }
});

router.post("/forgot-password", async (req, res) => {
  const { email } = req.body;

  if (!email) {
    return res.status(400).json({ message: "Email is required" });
  }

  try {
    await poolConnect;

    const result = await pool
      .request()
      .input("email", email)
      .query("SELECT id FROM users WHERE email = @email");

    if (result.recordset.length === 0) {
      return res.status(404).json({ message: "Account not found" });
    }

    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    const expire = new Date(Date.now() + 10 * 60 * 1000); // 10 mins

    await pool
      .request()
      .input("email", email)
      .input("otp", otp)
      .input("expire", expire).query(`
        UPDATE users
        SET reset_otp = @otp,
            reset_otp_expire = @expire
        WHERE email = @email
      `);

    await sendMail(
      email,
      "Password Reset OTP",
      `Your OTP is ${otp}. It expires in 10 minutes.`
    );

    res.json({ message: "OTP sent to email" });
  } catch (err) {
    console.error("FORGOT PASSWORD ERROR:", err);
    res.status(500).json({ message: "Server error" });
  }
});

router.post("/reset-password", async (req, res) => {
  const { email, otp, new_password } = req.body;

  if (!email || !otp || !new_password) {
    return res.status(400).json({ message: "Missing fields" });
  }

  try {
    await poolConnect;

    const result = await pool.request().input("email", email).input("otp", otp)
      .query(`
        SELECT id, reset_otp_expire
        FROM users
        WHERE email = @email AND reset_otp = @otp
      `);

    if (result.recordset.length === 0) {
      return res.status(400).json({ message: "Invalid OTP" });
    }

    const user = result.recordset[0];
    if (new Date(user.reset_otp_expire) < new Date()) {
      return res.status(400).json({ message: "OTP expired" });
    }
    const hashedPassword = await bcrypt.hash(new_password, 10);

    await pool.request().input("id", user.id).input("password", hashedPassword)
      .query(`
        UPDATE users
        SET password = @password,
            reset_otp = NULL,
            reset_otp_expire = NULL
        WHERE id = @id
      `);

    res.json({ message: "Password reset successfully" });
  } catch (err) {
    console.error("RESET PASSWORD ERROR:", err);
    res.status(500).json({ message: "Server error" });
  }
});

module.exports = router;
