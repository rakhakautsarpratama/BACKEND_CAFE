require('dotenv').config();
const db = require('./config/db');

async function checkDatabase() {
  console.log('\n======================================================');
  console.log('🔍 MEMERIKSA DATA DI AIVEN CLOUD MYSQL (defaultdb)');
  console.log('======================================================\n');

  try {
    // 1. Check Products
    const [products] = await db.query(`
      SELECT p.id, p.name AS nama_produk, p.price AS harga, p.stock AS stok, 
             c.name AS kategori, p.image AS link_gambar
      FROM products p
      LEFT JOIN categories c ON p.category_id = c.id
      ORDER BY p.id DESC
    `);
    console.log(`📦 TOTAL PRODUK DI AIVEN: ${products.length} Item\n`);
    console.table(products);

    // 2. Check Recent Orders
    const [orders] = await db.query(`
      SELECT id, order_number, customer_name, total_amount, payment_method, status, created_at
      FROM orders
      ORDER BY id DESC
      LIMIT 5
    `);
    console.log(`\n📋 5 PESANAN TERBARU:\n`);
    console.table(orders);

    console.log('\n✅ Koneksi ke Aiven Cloud MySQL berhasil & data aktif!\n');
    process.exit(0);
  } catch (err) {
    console.error('❌ Gagal membaca data dari Aiven:', err.message);
    process.exit(1);
  }
}

checkDatabase();
