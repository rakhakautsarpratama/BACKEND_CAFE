const express = require('express');
const router = express.Router();
const orderController = require('../controllers/orderController');
const { verifyToken, requireAdmin } = require('../middlewares/auth');

// Protected routes
router.post('/', verifyToken, orderController.createOrder);
router.get('/', verifyToken, orderController.getOrders);
router.get('/:id', verifyToken, orderController.getOrderById);

// Admin status update
router.put('/:id/status', verifyToken, requireAdmin, orderController.updateOrderStatus);

module.exports = router;

