const mysql = require('mysql2/promise');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../.env') });
require('dotenv').config();

const dbUri = process.env.DATABASE_URL;

let pool;

if (dbUri) {
  // Aiven MySQL Service URI: mysql://avnadmin:password@host:port/defaultdb?ssl-mode=REQUIRED
  pool = mysql.createPool({
    uri: dbUri,
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0,
    ssl: {
      rejectUnauthorized: false,
    },
  });
} else 
  {
  const isCloud = process.env.DB_HOST && process.env.DB_HOST !== 'localhost' && process.env.DB_HOST !== '127.0.0.1';
  pool = mysql.createPool({
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'db_kopi_asik',
    port: Number(process.env.DB_PORT) || 3306,
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0,
    ssl: {
      ca,
      rejectUnauthorized: true,
    }(isCloud || process.env.DB_SSL === 'true') ? { rejectUnauthorized: false } : undefined,
  });
}

// Test connection
(async () => {
  try {
    const connection = await pool.getConnection();
    console.log('✅ Connected to MySQL database:', process.env.DATABASE_URL ? 'Aiven Cloud' : (process.env.DB_NAME || 'db_kopi_asik'));
    connection.release();
  } catch (error) {
    console.error('❌ Database connection failed:', error.message);
  }
})();

module.exports = pool;
