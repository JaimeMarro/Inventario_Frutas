import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/fruta.dart';
import '../services/api_service.dart';
import 'detail_screen.dart';
import 'add_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Future que carga la lista de frutas
  late Future<List<Fruta>> _frutas;

  @override
  void initState() {
    super.initState();
    _cargarFrutas();
  }

  // Recarga la lista de frutas desde la API
  void _cargarFrutas() {
    setState(() {
      _frutas = ApiService.obtenerFrutas();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario de Frutas'),
        backgroundColor: Colors.green,
        elevation: 0,
      ),
      // Carga la lista de frutas
      body: FutureBuilder<List<Fruta>>(
        future: _frutas,
        builder: (context, snapshot) {
          // Mientras carga
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Si hay error
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 64),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _cargarFrutas,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final frutas = snapshot.data ?? [];

          // Si no hay frutas
          if (frutas.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_basket_outlined,
                      color: Colors.grey, size: 64),
                  const SizedBox(height: 16),
                  const Text('No hay frutas disponibles'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _agregarFruta(),
                    icon: const Icon(Icons.add),
                    label: const Text('Agregar Fruta'),
                  ),
                ],
              ),
            );
          }

          // Lista con pull-to-refresh
          return RefreshIndicator(
            onRefresh: () async {
              _cargarFrutas();
              await _frutas;
            },
            child: ListView.builder(
              itemCount: frutas.length,
              itemBuilder: (context, index) {
                final fruta = frutas[index];
                return _buildFrutaCard(context, fruta);
              },
            ),
          );
        },
      ),
      // Botón para agregar fruta
      floatingActionButton: FloatingActionButton(
        onPressed: _agregarFruta,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Construye la tarjeta de cada fruta
  Widget _buildFrutaCard(BuildContext context, Fruta fruta) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: () => _irAlDetalle(fruta),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Imagen de la fruta
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: fruta.imagenURL,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[300],
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.image_not_supported),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Datos de la fruta
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fruta.nombre,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Precio: \$${fruta.precio.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.inventory_2, size: 16, color: Colors.blue),
                        const SizedBox(width: 4),
                        Text(
                          'Existencia: ${fruta.existencia}',
                          style: TextStyle(
                            color: fruta.existencia > 0 ? Colors.green : Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  // Navega a la pantalla de detalle
  void _irAlDetalle(Fruta fruta) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(fruta: fruta, onUpdate: _cargarFrutas),
      ),
    );
  }

  // Navega a la pantalla de agregar fruta
  void _agregarFruta() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddScreen(onFrutaCreada: _cargarFrutas),
      ),
    );
  }
}
