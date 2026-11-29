const express = require('express');
const router = express.Router();
const dashboardController = require('../controllers/dashboardController');
const { verifyToken, requireAdmin } = require('../middlewares/auth');

// Admin only dashboard statistics
router.get('/stats', verifyToken, requireAdmin, dashboardController.getDashboardStats);

module.exports = router;

