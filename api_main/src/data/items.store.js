// Base de datos en memoria con frutas
// Se reinicia cuando se reinicia el server
let items = [
  { id: 1, nombre: 'Manzana', imagenURL: 'https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400', precio: 0.5, existencia: 100 },
  { id: 2, nombre: 'Plátano', imagenURL: 'https://img.icons8.com/color/96/000000/banana.png', precio: 0.3, existencia: 200 }
];

let nextId = 3;

// Devuelve todas las frutas
export function listItems() {
  return items;
}

// Busca una fruta por IDz
export function findItem(id) {
  return items.find(it => it.id === Number(id));
}

// Valida que tenga todos los campos correctos
function validateFullItem(data) {
  if (!data || typeof data !== 'object') return false;
  if (!data.nombre || typeof data.nombre !== 'string') return false;
  if (data.imagenURL === undefined || typeof data.imagenURL !== 'string') return false;
  if (typeof data.precio !== 'number' || Number.isNaN(data.precio) || data.precio < 0) return false;
  if (typeof data.existencia !== 'number' || !Number.isInteger(data.existencia) || data.existencia < 0) return false;
  return true;
}

// Valida campos parciales (para actualizar parcialmente)
function validatePartialItem(data) {
  if (!data || typeof data !== 'object') return false;
  if (data.nombre !== undefined && typeof data.nombre !== 'string') return false;
  if (data.imagenURL !== undefined && typeof data.imagenURL !== 'string') return false;
  if (data.precio !== undefined && (typeof data.precio !== 'number' || Number.isNaN(data.precio) || data.precio < 0)) return false;
  if (data.existencia !== undefined && (typeof data.existencia !== 'number' || !Number.isInteger(data.existencia) || data.existencia < 0)) return false;
  return true;
}

// Crea una nueva fruta
export function createItem(data) {
  if (!validateFullItem(data)) {
    throw new Error('invalid_item');
  }
  const newItem = { id: nextId++, ...data };
  items.push(newItem);
  return newItem;
}

// Actualiza una fruta completamente (reemplaza todos los campos)
export function replaceItem(id, data) {
  if (!validateFullItem(data)) {
    throw new Error('invalid_item');
  }
  const idx = items.findIndex(it => it.id === Number(id));
  if (idx === -1) return null;
  const updated = { id: Number(id), ...data };
  items[idx] = updated;
  return updated;
}

// Actualiza solo los campos que se envíen
export function patchItem(id, partial) {
  const idx = items.findIndex(it => it.id === Number(id));
  if (idx === -1) return null;
  if (!validatePartialItem(partial)) {
    throw new Error('invalid_item');
  }
  items[idx] = { ...items[idx], ...partial };
  return items[idx];
}

// Ajusta el inventario (suma o resta)
export function adjustStock(id, delta) {
  const idx = items.findIndex(it => it.id === Number(id));
  if (idx === -1) return null;
  const current = items[idx].existencia;
  const next = current + Number(delta);
  if (!Number.isInteger(next) || next < 0) {
    throw new Error('insufficient_stock');
  }
  items[idx].existencia = next;
  return items[idx];
}

// Elimina una fruta
export function deleteItem(id) {
  const idx = items.findIndex(it => it.id === Number(id));
  if (idx === -1) return false;
  items.splice(idx, 1);
  return true;
}
