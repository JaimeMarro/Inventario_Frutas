import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/fruta.dart';
import '../services/api_service.dart';
import 'edit_screen.dart';

class DetailScreen extends StatefulWidget {
  final Fruta fruta;
  final VoidCallback onUpdate;

  const DetailScreen({
    Key? key,
    required this.fruta,
    required this.onUpdate,
  }) : super(key: key);

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  // Fruta actual con información actualizada
  late Fruta _frutaActual;
  // Variable para mostrar loading mientras se realizan operaciones
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    _frutaActual = widget.fruta;
  }

  // Muestra mensajes al usuario
  void _mostrarMensaje(String mensaje, {bool esError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: esError ? Colors.red : Colors.green,
      ),
    );
  }

  // Ajusta la cantidad de inventario
  Future<void> _ajustarInventario(int delta) async {
    setState(() => _cargando = true);
    try {
      final frutaActualizada = await ApiService.ajustarInventario(_frutaActual.id, delta);
      setState(() => _frutaActual = frutaActualizada);
      widget.onUpdate();
      _mostrarMensaje(
        delta > 0 ? 'Inventario aumentado en $delta' : 'Inventario reducido en ${delta.abs()}',
      );
    } catch (e) {
      _mostrarMensaje(e.toString(), esError: true);
    } finally {
      setState(() => _cargando = false);
    }
  }

  // Elimina la fruta después de confirmar
  Future<void> _eliminarFruta() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de que deseas eliminar "${_frutaActual.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmado == true) {
      setState(() => _cargando = true);
      try {
        await ApiService.eliminarFruta(_frutaActual.id);
        widget.onUpdate();
        _mostrarMensaje('Fruta eliminada correctamente');
        Future.delayed(const Duration(milliseconds: 500), () {
          Navigator.pop(context);
        });
      } catch (e) {
        _mostrarMensaje(e.toString(), esError: true);
      } finally {
        setState(() => _cargando = false);
      }
    }
  }

  // Navega a la pantalla de editar
  void _irAEditar() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditScreen(
          fruta: _frutaActual,
          onFrutaActualizada: () {
            widget.onUpdate();
            _refrescarFruta();
          },
        ),
      ),
    );
  }

  // Recarga los datos de la fruta
  Future<void> _refrescarFruta() async {
    try {
      final frutaActualizada = await ApiService.obtenerFruta(_frutaActual.id);
      setState(() => _frutaActual = frutaActualizada);
    } catch (e) {
      _mostrarMensaje(e.toString(), esError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Fruta'),
        backgroundColor: Colors.green,
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Imagen grande de la fruta
                  Hero(
                    tag: 'fruta-${_frutaActual.id}',
                    child: CachedNetworkImage(
                      imageUrl: _frutaActual.imagenURL,
                      width: double.infinity,
                      height: 300,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[300],
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.image_not_supported, size: 64),
                      ),
                    ),
                  ),
                  // Información principal
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Nombre de la fruta
                        Text(
                          _frutaActual.nombre,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Tarjeta de precio
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                const Icon(Icons.attach_money, color: Colors.green),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Precio',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      '\$${_frutaActual.precio.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Tarjeta de existencia
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Existencia en Inventario',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${_frutaActual.existencia} unidades',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: _frutaActual.existencia > 0
                                            ? Colors.green
                                            : Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Sección de controles de inventario
                        const Text(
                          'Ajustar Inventario',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Botones de ±1
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _ajustarInventario(-1),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                icon: const Icon(Icons.remove),
                                label: const Text('Disminuir'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _ajustarInventario(1),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                ),
                                icon: const Icon(Icons.add),
                                label: const Text('Aumentar'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Botones de ±10
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _ajustarInventario(-10),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                ),
                                icon: const Icon(Icons.remove),
                                label: const Text('(-10)'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _ajustarInventario(10),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                ),
                                icon: const Icon(Icons.add),
                                label: const Text('(+10)'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Botón para editar
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _irAEditar(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.edit),
                            label: const Text('Editar Fruta'),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Botón para eliminar
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _eliminarFruta,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade600,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.delete),
                            label: const Text('Eliminar Fruta'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
