const multer = require('multer');
const path = require('path');

// Use memoryStorage so uploads work across both serverless (Vercel) and local without disk EROFS issues
const storage = multer.memoryStorage();

const fileFilter = (req, file, cb) => {
  const allowedMime = [
    'image/jpeg',
    'image/png',
    'image/webp',
    'image/jpg',
    'image/pjpeg',
    'image/jfif',
    'application/octet-stream',
  ];
  const ext = path.extname(file.originalname).toLowerCase();
  const allowedExt = ['.jpg', '.jpeg', '.png', '.webp'];

  if (allowedMime.includes(file.mimetype.toLowerCase()) || allowedExt.includes(ext)) {
    cb(null, true);
  } else {
    cb(new Error('Format file tidak didukung! Harap unggah gambar JPG, PNG, atau WEBP.'), false);
  }
};

const upload = multer({
  storage: storage,
  limits: { fileSize: 10 * 1024 * 1024 }, // 10 MB max
  fileFilter: fileFilter,
});

module.exports = upload;
