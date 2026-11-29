const fs = require('fs');
const path = require('path');
const cloudinary = require('./config/cloudinary');
const pool = require('./config/db');

async function migrateImages() {
  console.log('🚀 Mulai upload gambar lokal ke Cloudinary...');

  const [products] = await pool.query('SELECT id, name, image FROM products');
  
  for (const product of products) {
    if (!product.image) continue;
    
    // Skip if already a Cloudinary or HTTPS URL
    if (product.image.startsWith('http://') || product.image.startsWith('https://')) {
      console.log(`⏩ [ID ${product.id}] ${product.name} sudah menggunakan Cloud URL: ${product.image}`);
      continue;
    }

    const localPath = path.join(__dirname, 'uploads', product.image);
    if (!fs.existsSync(localPath)) {
      console.warn(`⚠️ [ID ${product.id}] File lokal ${product.image} tidak ditemukan di uploads/`);
      continue;
    }

    try {
      console.log(`⏳ [ID ${product.id}] Mengunggah ${product.image} ke Cloudinary...`);
      const result = await cloudinary.uploader.upload(localPath, {
        folder: 'kopi_asik/products',
        resource_type: 'image',
      });

      const secureUrl = result.secure_url;
      await pool.query('UPDATE products SET image = ? WHERE id = ?', [secureUrl, product.id]);
      console.log(`✅ [ID ${product.id}] ${product.name} BERHASIL diupdate -> ${secureUrl}`);
    } catch (err) {
      console.error(`❌ [ID ${product.id}] Gagal upload ${product.image}:`, err.message);
    }
  }

  console.log('🎉 Selesai upload seluruh gambar ke Cloudinary!');
  process.exit(0);
}

migrateImages().catch((err) => {
  console.error('Migration error:', err);
  process.exit(1);
});
