  const mysql = require("mysql2/promise");// Import mysql2 library (promise-based version for async/await)

const db = mysql.createPool({//connection pool to manage multiple connections to the database
  host: process.env.DB_HOST || "localhost",//
  port: Number(process.env.DB_PORT) || 3306,// Convert DB_PORT to a number, default to 3306 if not provided
  user: process.env.DB_USER || "root",// Default to "root" if DB_USER is not provided
  password: process.env.DB_PASSWORD || "",// Default to an empty string if DB_PASSWORD is not provided
  database: process.env.DB_NAME || "freshfit",// Default to "freshfit" if DB_NAME is not provided
});

module.exports = db;//
