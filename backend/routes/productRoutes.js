const express = require('express');
const router = express.Router();
const productController = require('../controllers/productController');
const { verifyToken, requireAdmin } = require('../middlewares/auth');
const upload = require('../middlewares/upload');

// Public read
router.get('/', productController.getAllProducts);
router.get('/:id', productController.getProductById);

// Admin only write with file upload
router.post('/', verifyToken, requireAdmin, upload.single('image'), productController.createProduct);
router.put('/:id', verifyToken, requireAdmin, upload.single('image'), productController.updateProduct);
router.delete('/:id', verifyToken, requireAdmin, productController.deleteProduct);

module.exports = router;

