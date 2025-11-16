import express from 'express';
import cors from 'cors';
import itemsRoutes from './src/routes/items.routes.js';

const app = express();

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Health check
app.get('/health', (_req, res) => res.json({ ok: true, uptime: process.uptime() }));

// Rutas de frutas
app.use('/items', itemsRoutes);

export default app;
