const cloudinary = require('cloudinary').v2;
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../.env') });
require('dotenv').config();

cloudinary.config({
  cloud_name: process.env.CLOUDINARY_CLOUD_NAME || 'adazq88u',
  api_key: process.env.CLOUDINARY_API_KEY || '687942257754757',
  api_secret: process.env.CLOUDINARY_API_SECRET || 'm11-EskH_v01wCoT2M6souvZDKM',
  secure: true,
});

module.exports = cloudinary;
