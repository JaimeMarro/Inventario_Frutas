import {
  listItems,
  findItem,
  createItem,
  replaceItem,
  patchItem,
  deleteItem,
  adjustStock
} from '../data/items.store.js';

// Obtiene todas las frutas
export function getAll(_req, res) {
  res.json(listItems());
}

// Obtiene una fruta por ID
export function getOne(req, res) {
  const item = findItem(req.params.id);
  if (!item) return res.status(404).json({ message: 'Item no encontrado' });
  res.json(item);
}

// Crea una nueva fruta
export function create(req, res) {
  try {
    const newItem = createItem(req.body);
    return res.status(201).json(newItem);
  } catch (err) {
    if (err.message === 'invalid_item') return res.status(400).json({ message: 'Datos inválidos' });
    return res.status(500).json({ message: 'Error interno' });
  }
}

// Reemplaza una fruta completamente
export function replace(req, res) {
  try {
    const updated = replaceItem(req.params.id, req.body);
    if (!updated) return res.status(404).json({ message: 'Item no encontrado' });
    return res.json(updated);
  } catch (err) {
    if (err.message === 'invalid_item') return res.status(400).json({ message: 'Datos inválidos' });
    return res.status(500).json({ message: 'Error interno' });
  }
}

// Actualiza parcialmente una fruta
export function patch(req, res) {
  try {
    const updated = patchItem(req.params.id, req.body);
    if (!updated) return res.status(404).json({ message: 'Item no encontrado' });
    return res.json(updated);
  } catch (err) {
    if (err.message === 'invalid_item') return res.status(400).json({ message: 'Datos inválidos' });
    return res.status(500).json({ message: 'Error interno' });
  }
}

// Elimina una fruta
export function remove(req, res) {
  const ok = deleteItem(req.params.id);
  if (!ok) return res.status(404).json({ message: 'Item no encontrado' });
  return res.status(204).send();
}

// Ajusta el inventario de una fruta
export function adjust(req, res) {
  const delta = Number(req.body.delta);
  if (Number.isNaN(delta) || !Number.isInteger(delta)) return res.status(400).json({ message: 'Delta inválido' });
  try {
    const updated = adjustStock(req.params.id, delta);
    if (!updated) return res.status(404).json({ message: 'Item no encontrado' });
    return res.json(updated);
  } catch (err) {
    if (err.message === 'insufficient_stock') return res.status(400).json({ message: 'Existencia insuficiente' });
    return res.status(500).json({ message: 'Error interno' });
  }
}