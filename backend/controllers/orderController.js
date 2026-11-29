const db = require('../config/db');

const createOrder = async (req, res) => {
  const connection = await db.getConnection();
  try {
    await connection.beginTransaction();

    const { items, customer_name, payment_method, notes } = req.body;
    const userId = req.user ? req.user.id : null;

    if (!items || !Array.isArray(items) || items.length === 0) {
      await connection.rollback();
      connection.release();
      return res.status(400).json({
        success: false,
        message: 'Pesanan harus berisi minimal 1 item produk!',
      });
    }

    let totalAmount = 0;
    const orderItemsData = [];

    for (const item of items) {
      const [prodRows] = await connection.query(
        'SELECT id, name, price, stock FROM products WHERE id = ? FOR UPDATE',
        [item.product_id]
      );

      if (prodRows.length === 0) {
        await connection.rollback();
        connection.release();
        return res.status(400).json({
          success: false,
          message: `Produk dengan ID ${item.product_id} tidak ditemukan.`,
        });
      }

      const product = prodRows[0];
      const qty = parseInt(item.quantity, 10) || 1;

      if (product.stock < qty) {
        await connection.rollback();
        connection.release();
        return res.status(400).json({
          success: false,
          message: `Stok untuk "${product.name}" tidak mencukupi! Tersisa: ${product.stock}`,
        });
      }

      const price = parseFloat(product.price);
      const subtotal = price * qty;
      totalAmount += subtotal;

      orderItemsData.push({
        product_id: product.id,
        quantity: qty,
        price: price,
        subtotal: subtotal,
      });

      // Reduce product stock
      await connection.query('UPDATE products SET stock = stock - ? WHERE id = ?', [qty, product.id]);
    }

    const orderNumber = `ORD-${Date.now()}-${Math.floor(100 + Math.random() * 900)}`;
    const custName = customer_name || (req.user ? req.user.name : 'Tamu');

    const [orderResult] = await connection.query(
      `INSERT INTO orders (order_number, user_id, customer_name, total_amount, payment_method, notes, status)
       VALUES (?, ?, ?, ?, ?, ?, 'pending')`,
      [
        orderNumber,
        userId,
        custName,
        totalAmount,
        payment_method || 'Cash',
        notes || '',
      ]
    );

    const orderId = orderResult.insertId;

    for (const oi of orderItemsData) {
      await connection.query(
        `INSERT INTO order_items (order_id, product_id, quantity, price, subtotal)
         VALUES (?, ?, ?, ?, ?)`,
        [orderId, oi.product_id, oi.quantity, oi.price, oi.subtotal]
      );
    }

    await connection.commit();
    connection.release();

    return res.status(201).json({
      success: true,
      message: 'Pesanan berhasil dibuat!',
      data: {
        id: orderId,
        order_number: orderNumber,
        customer_name: custName,
        total_amount: totalAmount,
        payment_method: payment_method || 'Cash',
        status: 'pending',
        notes: notes || '',
        items_count: orderItemsData.length,
      },
    });
  } catch (error) {
    await connection.rollback();
    connection.release();
    console.error('createOrder error:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal membuat pesanan.',
      error: error.message,
    });
  }
};

const getOrders = async (req, res) => {
  try {
    const user = req.user;
    let query = `
      SELECT o.*, u.email as user_email
      FROM orders o
      LEFT JOIN users u ON o.user_id = u.id
    `;
    const params = [];

    // If customer, only view own orders
    if (user.role !== 'admin') {
      query += ' WHERE o.user_id = ?';
      params.push(user.id);
    }

    query += ' ORDER BY o.id DESC';

    const [orders] = await db.query(query, params);

    // Fetch items for each order
    const formattedOrders = [];
    for (const ord of orders) {
      const [items] = await db.query(
        `SELECT oi.*, p.name AS product_name, p.image AS product_image
         FROM order_items oi
         JOIN products p ON oi.product_id = p.id
         WHERE oi.order_id = ?`,
        [ord.id]
      );

      formattedOrders.push({
        ...ord,
        total_amount: Number(ord.total_amount),
        items: items.map((i) => ({
          ...i,
          price: Number(i.price),
          subtotal: Number(i.subtotal),
        })),
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Daftar pesanan berhasil diambil.',
      count: formattedOrders.length,
      data: formattedOrders,
    });
  } catch (error) {
    console.error('getOrders error:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil data pesanan.',
      error: error.message,
    });
  }
};

const getOrderById = async (req, res) => {
  try {
    const { id } = req.params;
    const user = req.user;

    const [orderRows] = await db.query('SELECT * FROM orders WHERE id = ? LIMIT 1', [id]);
    if (orderRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Pesanan tidak ditemukan.',
      });
    }

    const order = orderRows[0];

    // Non-admin can only view their own order
    if (user.role !== 'admin' && order.user_id !== user.id) {
      return res.status(403).json({
        success: false,
        message: 'Akses ditolak untuk pesanan ini.',
      });
    }

    const [items] = await db.query(
      `SELECT oi.*, p.name AS product_name, p.image AS product_image
       FROM order_items oi
       JOIN products p ON oi.product_id = p.id
       WHERE oi.order_id = ?`,
      [id]
    );

    return res.status(200).json({
      success: true,
      message: 'Detail pesanan ditemukan.',
      data: {
        ...order,
        total_amount: Number(order.total_amount),
        items: items.map((i) => ({
          ...i,
          price: Number(i.price),
          subtotal: Number(i.subtotal),
        })),
      },
    });
  } catch (error) {
    console.error('getOrderById error:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil detail pesanan.',
      error: error.message,
    });
  }
};

const updateOrderStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    const validStatuses = ['pending', 'processing', 'completed', 'cancelled'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({
        success: false,
        message: 'Status tidak valid! Pilihan: pending, processing, completed, cancelled',
      });
    }

    const [existing] = await db.query('SELECT id, status FROM orders WHERE id = ? LIMIT 1', [id]);
    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Pesanan tidak ditemukan.',
      });
    }

    await db.query('UPDATE orders SET status = ? WHERE id = ?', [status, id]);

    return res.status(200).json({
      success: true,
      message: `Status pesanan berhasil diperbarui menjadi "${status}".`,
      data: { id: Number(id), status },
    });
  } catch (error) {
    console.error('updateOrderStatus error:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui status pesanan.',
      error: error.message,
    });
  }
};

module.exports = {
  createOrder,
  getOrders,
  getOrderById,
  updateOrderStatus,
};

