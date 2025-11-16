import { Router } from 'express';
import { getAll, getOne, create, replace, patch, remove, adjust } from '../controller/items.controller.js';

const router = Router();

// GET todas las frutas
router.get('/', getAll);
// GET una fruta por ID
router.get('/:id', getOne);
// POST crear fruta
router.post('/', create);
// PUT actualizar fruta
router.put('/:id', replace);
// PATCH actualizar parcial
router.patch('/:id', patch);
// PATCH ajustar inventario
router.patch('/:id/adjust', adjust);
// DELETE eliminar fruta
router.delete('/:id', remove);

export default router;
