import categoryRoutes from './routes/categoryRoutes.js';
import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import path from 'path';
import db from './config/db.js';
import authRoutes from './routes/authRoutes.js';
import productRoutes from './routes/productRoutes.js';
import cartRoutes from './routes/cartRoutes.js';
import orderRoutes from './routes/orderRoutes.js';
dotenv.config();
import multer from 'multer';

const app = express();

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use('/api/auth', authRoutes);
app.use('/api/categories', categoryRoutes);
app.use('/api/products', productRoutes);
app.use('/api/cart', cartRoutes);
app.use('/api/orders', orderRoutes);


// // Akses gambar yang sudah diupload
// app.use('/uploads', express.static(path.join(process.cwd(), 'uploads')));

// Halaman utama API
app.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'KopiKita API berhasil berjalan!'
  });
});

// Cek koneksi database
app.get('/api/health', async (req, res) => {
  try {
    await db.query('SELECT 1');

    res.status(200).json({
      success: true,
      message: 'Database KopiKita berhasil terhubung!'
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Koneksi database gagal!',
      error: String(error)
    });
  }
});


app.use((err: any, req: express.Request, res: express.Response, next: express.NextFunction) => {
  console.error('ERROR BACKEND:', err);

  if (err instanceof multer.MulterError) {
    return res.status(400).json({
      success: false,
      message: err.message
    });
  }

  if (err.message === 'File harus berupa JPG, PNG, atau WEBP') {
    return res.status(400).json({
      success: false,
      message: err.message
    });
  }

  return res.status(500).json({
    success: false,
    message: 'Terjadi kesalahan pada server',
    error: err.message
  });
});


export default app;
