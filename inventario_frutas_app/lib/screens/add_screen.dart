import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AddScreen extends StatefulWidget {
  final VoidCallback onFrutaCreada;

  const AddScreen({Key? key, required this.onFrutaCreada}) : super(key: key);

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  // Controladores para los campos del formulario
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _imagenURLController = TextEditingController();
  final _precioController = TextEditingController();
  final _existenciaController = TextEditingController();
  // Variable para mostrar loading mientras se crea la fruta
  bool _cargando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _imagenURLController.dispose();
    _precioController.dispose();
    _existenciaController.dispose();
    super.dispose();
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

  // Crea la fruta con los datos del formulario
  Future<void> _crearFruta() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _cargando = true);

    try {
      final nombre = _nombreController.text.trim();
      final imagenURL = _imagenURLController.text.trim();
      final precio = double.parse(_precioController.text);
      final existencia = int.parse(_existenciaController.text);

      await ApiService.crearFruta(
        nombre: nombre,
        imagenURL: imagenURL,
        precio: precio,
        existencia: existencia,
      );

      widget.onFrutaCreada();
      _mostrarMensaje('Fruta creada correctamente');

      Future.delayed(const Duration(milliseconds: 500), () {
        Navigator.pop(context);
      });
    } catch (e) {
      _mostrarMensaje(e.toString(), esError: true);
    } finally {
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar Nueva Fruta'),
        backgroundColor: Colors.green,
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Campo nombre de la fruta
                    Text(
                      'Nombre de la Fruta',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nombreController,
                      decoration: InputDecoration(
                        hintText: 'Ej: Manzana Roja',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.shopping_basket),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Por favor, ingresa el nombre de la fruta';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Campo URL de la imagen
                    Text(
                      'URL de la Imagen',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _imagenURLController,
                      decoration: InputDecoration(
                        hintText: 'https://ejemplo.com/imagen.jpg',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.image),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Por favor, ingresa la URL de la imagen';
                        }
                        if (!value.startsWith('http')) {
                          return 'La URL debe comenzar con http o https';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Campo precio
                    Text(
                      'Precio (\$)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _precioController,
                      decoration: InputDecoration(
                        hintText: '0.00',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.attach_money),
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Por favor, ingresa el precio';
                        }
                        try {
                          final precio = double.parse(value);
                          if (precio < 0) {
                            return 'El precio no puede ser negativo';
                          }
                        } catch (e) {
                          return 'Ingresa un número válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Campo existencia
                    Text(
                      'Existencia (unidades)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _existenciaController,
                      decoration: InputDecoration(
                        hintText: '0',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.inventory_2),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Por favor, ingresa la existencia';
                        }
                        try {
                          final existencia = int.parse(value);
                          if (existencia < 0) {
                            return 'La existencia no puede ser negativa';
                          }
                        } catch (e) {
                          return 'Ingresa un número entero válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),

                    // Botón para crear la fruta
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _crearFruta,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.add_circle),
                        label: const Text(
                          'Crear Fruta',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Botón para cancelar
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Cancelar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
