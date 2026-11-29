const db = require('../config/db');

const getDashboardStats = async (req, res) => {
  try {
    // 1. Total revenue (completed orders)
    const [revRows] = await db.query(
      "SELECT COALESCE(SUM(total_amount), 0) AS total_revenue FROM orders WHERE status = 'completed'"
    );

    // 2. Total orders count
    const [orderCountRows] = await db.query('SELECT COUNT(*) AS total_orders FROM orders');

    // 3. Total products count & total stock
    const [prodRows] = await db.query(
      'SELECT COUNT(*) AS total_products, COALESCE(SUM(stock), 0) AS total_stock FROM products'
    );

    // 4. Total customers count
    const [userRows] = await db.query(
      "SELECT COUNT(*) AS total_customers FROM users WHERE role = 'costumer'"
    );

    // 5. Orders by status count
    const [statusRows] = await db.query(`
      SELECT status, COUNT(*) AS count
      FROM orders
      GROUP BY status
    `);

    // 6. Recent 5 orders
    const [recentOrders] = await db.query(`
      SELECT o.id, o.order_number, o.customer_name, o.total_amount, o.status, o.created_at
      FROM orders o
      ORDER BY o.id DESC
      LIMIT 5
    `);

    return res.status(200).json({
      success: true,
      message: 'Statistik dashboard berhasil diambil.',
      data: {
        total_revenue: Number(revRows[0].total_revenue),
        total_orders: Number(orderCountRows[0].total_orders),
        total_products: Number(prodRows[0].total_products),
        total_stock: Number(prodRows[0].total_stock),
        total_customers: Number(userRows[0].total_customers),
        status_breakdown: statusRows,
        recent_orders: recentOrders.map((o) => ({
          ...o,
          total_amount: Number(o.total_amount),
        })),
      },
    });
  } catch (error) {
    console.error('getDashboardStats error:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil data statistik dashboard.',
      error: error.message,
    });
  }
};

module.exports = {
  getDashboardStats,
};

