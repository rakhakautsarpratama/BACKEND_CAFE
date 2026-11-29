const db = require('../config/db');
const fs = require('fs');
const path = require('path');
const cloudinary = require('../config/cloudinary');

const getImageUrl = (req, imageName) => {
  if (!imageName) return null;
  // If already absolute URL (like Cloudinary https://res.cloudinary.com/...)
  if (imageName.startsWith('http://') || imageName.startsWith('https://')) {
    return imageName;
  }
  const protocol = req.protocol;
  const host = req.get('host');
  return `${protocol}://${host}/uploads/${imageName}`;
};

const uploadToCloudinary = async (fileOrPath) => {
  if (!fileOrPath) return null;
  try {
    let uploadSource;
    if (typeof fileOrPath === 'object' && fileOrPath.buffer) {
      // Memory storage: convert buffer to base64 Data URI
      const b64 = Buffer.from(fileOrPath.buffer).toString('base64');
      uploadSource = `data:${fileOrPath.mimetype || 'image/jpeg'};base64,${b64}`;
    } else if (typeof fileOrPath === 'object' && fileOrPath.path) {
      uploadSource = fileOrPath.path;
    } else {
      uploadSource = fileOrPath;
    }

    const result = await cloudinary.uploader.upload(uploadSource, {
      folder: 'kopi_asik/products',
      resource_type: 'image',
    });

    // Remove temporary local file if on disk
    if (typeof uploadSource === 'string' && !uploadSource.startsWith('data:') && fs.existsSync(uploadSource)) {
      try {
        fs.unlinkSync(uploadSource);
      } catch (e) {}
    }
    return result.secure_url;
  } catch (err) {
    console.error('Cloudinary upload error:', err);
    return null;
  }
};

const deleteFromCloudinary = async (imageUrl) => {
  if (!imageUrl || !imageUrl.includes('res.cloudinary.com')) return;
  try {
    const parts = imageUrl.split('/upload/');
    if (parts.length > 1) {
      const publicIdWithExt = parts[1].replace(/^v\d+\//, '');
      const publicId = publicIdWithExt.substring(0, publicIdWithExt.lastIndexOf('.'));
      if (publicId) {
        await cloudinary.uploader.destroy(publicId);
      }
    }
  } catch (err) {
    console.error('Cloudinary delete error:', err);
  }
};

const getAllProducts = async (req, res) => {
  try {
    const { category_id, search } = req.query;

    let query = `
      SELECT p.*, c.name AS category_name
      FROM products p
      JOIN categories c ON p.category_id = c.id
      WHERE 1=1
    `;
    const params = [];

    if (category_id && category_id !== '0' && category_id !== '') {
      query += ' AND p.category_id = ?';
      params.push(category_id);
    }

    if (search && search.trim() !== '') {
      query += ' AND (p.name LIKE ? OR p.description LIKE ?)';
      params.push(`%${search.trim()}%`, `%${search.trim()}%`);
    }

    query += ' ORDER BY p.id DESC';

    const [rows] = await db.query(query, params);

    const formatted = rows.map((item) => ({
      ...item,
      price: Number(item.price),
      stock: Number(item.stock),
      image_url: getImageUrl(req, item.image),
    }));

    return res.status(200).json({
      success: true,
      message: 'Daftar produk berhasil diambil.',
      count: formatted.length,
      data: formatted,
    });
  } catch (error) {
    console.error('getAllProducts error:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil data produk.',
      error: error.message,
    });
  }
};

const getProductById = async (req, res) => {
  try {
    const { id } = req.params;

    const [rows] = await db.query(
      `SELECT p.*, c.name AS category_name
       FROM products p
       JOIN categories c ON p.category_id = c.id
       WHERE p.id = ? LIMIT 1`,
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan.',
      });
    }

    const product = {
      ...rows[0],
      price: Number(rows[0].price),
      stock: Number(rows[0].stock),
      image_url: getImageUrl(req, rows[0].image),
    };

    return res.status(200).json({
      success: true,
      message: 'Detail produk ditemukan.',
      data: product,
    });
  } catch (error) {
    console.error('getProductById error:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil detail produk.',
      error: error.message,
    });
  }
};

const createProduct = async (req, res) => {
  try {
    const { category_id, name, description, price, stock } = req.body;

    if (!category_id || !name || price === undefined) {
      if (req.file && req.file.path && fs.existsSync(req.file.path)) {
        try {
          fs.unlinkSync(req.file.path);
        } catch (e) {}
      }
      return res.status(400).json({
        success: false,
        message: 'Kategori, nama produk, dan harga wajib diisi!',
      });
    }

    // Verify category exists
    const [cat] = await db.query('SELECT id FROM categories WHERE id = ? LIMIT 1', [category_id]);
    if (cat.length === 0) {
      if (req.file && req.file.path && fs.existsSync(req.file.path)) {
        try {
          fs.unlinkSync(req.file.path);
        } catch (e) {}
      }
      return res.status(400).json({
        success: false,
        message: 'Kategori yang dipilih tidak valid!',
      });
    }

    // Upload to Cloudinary if file provided
    let imageName = null;
    if (req.file) {
      imageName = await uploadToCloudinary(req.file);
    }

    const [result] = await db.query(
      `INSERT INTO products (category_id, name, description, price, stock, image)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [
        category_id,
        name.trim(),
        description || '',
        parseFloat(price) || 0,
        parseInt(stock, 10) || 0,
        imageName,
      ]
    );

    const [created] = await db.query(
      `SELECT p.*, c.name AS category_name
       FROM products p
       JOIN categories c ON p.category_id = c.id
       WHERE p.id = ?`,
      [result.insertId]
    );

    const product = {
      ...created[0],
      price: Number(created[0].price),
      stock: Number(created[0].stock),
      image_url: getImageUrl(req, created[0].image),
    };

    return res.status(201).json({
      success: true,
      message: 'Produk berhasil ditambahkan!',
      data: product,
    });
  } catch (error) {
    console.error('createProduct error:', error);
    if (req.file && req.file.path && fs.existsSync(req.file.path)) {
      try {
        fs.unlinkSync(req.file.path);
      } catch (e) {}
    }
    return res.status(500).json({
      success: false,
      message: 'Gagal menambahkan produk.',
      error: error.message,
    });
  }
};

const updateProduct = async (req, res) => {
  try {
    const { id } = req.params;
    const { category_id, name, description, price, stock } = req.body;

    const [existing] = await db.query('SELECT * FROM products WHERE id = ? LIMIT 1', [id]);
    if (existing.length === 0) {
      if (req.file && req.file.path && fs.existsSync(req.file.path)) {
        try {
          fs.unlinkSync(req.file.path);
        } catch (e) {}
      }
      return res.status(404).json({
        success: false,
        message: 'Produk yang akan diedit tidak ditemukan.',
      });
    }

    const oldProduct = existing[0];
    let imageName = oldProduct.image;

    if (req.file) {
      const newImageUrl = await uploadToCloudinary(req.file);
      if (oldProduct.image) {
        if (oldProduct.image.includes('res.cloudinary.com')) {
          await deleteFromCloudinary(oldProduct.image);
        } else {
          // Remove old local file if not seed image
          const oldPath = path.join(__dirname, '../uploads', oldProduct.image);
          if (
            fs.existsSync(oldPath) &&
            !['latte.jpg', 'caramel_macchiato.jpg', 'americano.jpg', 'cappuccino.jpg', 'matcha.jpg', 'chocolate.jpg', 'croissant.jpg', 'fries.jpg'].includes(oldProduct.image)
          ) {
            try {
              fs.unlinkSync(oldPath);
            } catch (e) {}
          }
        }
      }
      imageName = newImageUrl;
    }

    await db.query(
      `UPDATE products 
       SET category_id = ?, name = ?, description = ?, price = ?, stock = ?, image = ?
       WHERE id = ?`,
      [
        category_id !== undefined ? category_id : oldProduct.category_id,
        name !== undefined ? name.trim() : oldProduct.name,
        description !== undefined ? description : oldProduct.description,
        price !== undefined ? parseFloat(price) : oldProduct.price,
        stock !== undefined ? parseInt(stock, 10) : oldProduct.stock,
        imageName,
        id,
      ]
    );

    const [updated] = await db.query(
      `SELECT p.*, c.name AS category_name
       FROM products p
       JOIN categories c ON p.category_id = c.id
       WHERE p.id = ?`,
      [id]
    );

    const product = {
      ...updated[0],
      price: Number(updated[0].price),
      stock: Number(updated[0].stock),
      image_url: getImageUrl(req, updated[0].image),
    };

    return res.status(200).json({
      success: true,
      message: 'Produk berhasil diperbarui!',
      data: product,
    });
  } catch (error) {
    console.error('updateProduct error:', error);
    if (req.file && req.file.path && fs.existsSync(req.file.path)) {
      try {
        fs.unlinkSync(req.file.path);
      } catch (e) {}
    }
    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui produk.',
      error: error.message,
    });
  }
};

const deleteProduct = async (req, res) => {
  try {
    const { id } = req.params;

    const [existing] = await db.query('SELECT * FROM products WHERE id = ? LIMIT 1', [id]);
    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan.',
      });
    }

    const product = existing[0];

    await db.query('DELETE FROM products WHERE id = ?', [id]);

    if (product.image) {
      if (product.image.includes('res.cloudinary.com')) {
        await deleteFromCloudinary(product.image);
      } else {
        const imgPath = path.join(__dirname, '../uploads', product.image);
        if (
          fs.existsSync(imgPath) &&
          !['latte.jpg', 'caramel_macchiato.jpg', 'americano.jpg', 'cappuccino.jpg', 'matcha.jpg', 'chocolate.jpg', 'croissant.jpg', 'fries.jpg'].includes(product.image)
        ) {
          try {
            fs.unlinkSync(imgPath);
          } catch (e) {}
        }
      }
    }

    return res.status(200).json({
      success: true,
      message: `Produk "${product.name}" berhasil dihapus.`,
    });
  } catch (error) {
    console.error('deleteProduct error:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal menghapus produk.',
      error: error.message,
    });
  }
};

module.exports = {
  getAllProducts,
  getProductById,
  createProduct,
  updateProduct,
  deleteProduct,
};
