const fs = require('fs');
const path = require('path');
const mysql = require('mysql2/promise');
require('dotenv').config();

async function migrateDatabase(customUri) {
  const connectionString = customUri || process.env.DATABASE_URL;
  let connection;

  try {
    console.log('🔄 Connecting to database for migration...');
    if (connectionString) {
      connection = await mysql.createConnection({
        uri: connectionString,
        ssl: { rejectUnauthorized: false },
        multipleStatements: true,
      });
    } else {
      connection = await mysql.createConnection({
        host: process.env.DB_HOST || 'localhost',
        user: process.env.DB_USER || 'root',
        password: process.env.DB_PASSWORD || '',
        database: process.env.DB_NAME || 'defaultdb',
        port: Number(process.env.DB_PORT) || 3306,
        ssl: (process.env.DB_HOST && process.env.DB_HOST !== 'localhost' && process.env.DB_HOST !== '127.0.0.1')
          ? { rejectUnauthorized: false }
          : undefined,
        multipleStatements: true,
      });
    }

    console.log('✅ Connected successfully to database!');

    const sqlFilePath = path.join(__dirname, 'database.sql');
    let sql = fs.readFileSync(sqlFilePath, 'utf8');

    // On Aiven, users usually don't have CREATE DATABASE permission or already have defaultdb.
    // If running on Aiven defaultdb, we strip CREATE DATABASE IF NOT EXISTS `db_kopi_asik`; USE `db_kopi_asik`;
    if (connectionString && connectionString.includes('aivencloud.com')) {
      sql = sql.replace(/CREATE DATABASE IF NOT EXISTS `db_kopi_asik`;/gi, '-- skipped create database on aiven');
      sql = sql.replace(/USE `db_kopi_asik`;/gi, '-- skipped use database on aiven');
    }

    console.log('🚀 Executing database migration & seeding...');
    await connection.query(sql);

    console.log('🎉 Database migration & seeding completed successfully!');
  } catch (err) {
    console.error('❌ Migration failed:', err.message);
  } finally {
    if (connection) await connection.end();
  }
}

if (require.main === module) {
  const targetUri = process.argv[2];
  migrateDatabase(targetUri);
}

module.exports = { migrateDatabase };
