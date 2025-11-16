import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/fruta.dart';

// Servicio para conectarse a la API
class ApiService {
  static const String baseUrl = 'http://localhost:3000';
  static const String itemsEndpoint = '$baseUrl/items';

  // GET todas las frutas
  static Future<List<Fruta>> obtenerFrutas() async {
    try {
      final response = await http.get(Uri.parse(itemsEndpoint));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        return jsonData.map((item) => Fruta.fromJson(item)).toList();
      } else {
        throw Exception('Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al obtener frutas: $e');
    }
  }

  // GET una fruta por ID
  static Future<Fruta> obtenerFruta(int id) async {
    try {
      final response = await http.get(Uri.parse('$itemsEndpoint/$id'));

      if (response.statusCode == 200) {
        return Fruta.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al obtener fruta: $e');
    }
  }

  // POST crear una fruta
  static Future<Fruta> crearFruta({
    required String nombre,
    required String imagenURL,
    required double precio,
    required int existencia,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(itemsEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nombre': nombre,
          'imagenURL': imagenURL,
          'precio': precio,
          'existencia': existencia,
        }),
      );

      if (response.statusCode == 201) {
        return Fruta.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al crear fruta: $e');
    }
  }

  // PUT actualizar completamente una fruta
  static Future<Fruta> actualizarFruta(
    int id, {
    required String nombre,
    required String imagenURL,
    required double precio,
    required int existencia,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$itemsEndpoint/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nombre': nombre,
          'imagenURL': imagenURL,
          'precio': precio,
          'existencia': existencia,
        }),
      );

      if (response.statusCode == 200) {
        return Fruta.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al actualizar fruta: $e');
    }
  }

  // PATCH actualizar parcialmente una fruta
  static Future<Fruta> actualizarFrutaParcial(
    int id, {
    String? nombre,
    String? imagenURL,
    double? precio,
    int? existencia,
  }) async {
    try {
      final Map<String, dynamic> body = {};
      if (nombre != null) body['nombre'] = nombre;
      if (imagenURL != null) body['imagenURL'] = imagenURL;
      if (precio != null) body['precio'] = precio;
      if (existencia != null) body['existencia'] = existencia;

      final response = await http.patch(
        Uri.parse('$itemsEndpoint/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return Fruta.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al actualizar fruta: $e');
    }
  }

  // PATCH ajustar inventario
  static Future<Fruta> ajustarInventario(int id, int delta) async {
    try {
      final response = await http.patch(
        Uri.parse('$itemsEndpoint/$id/adjust'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'delta': delta}),
      );

      if (response.statusCode == 200) {
        return Fruta.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al ajustar inventario: $e');
    }
  }

  // DELETE eliminar una fruta
  static Future<void> eliminarFruta(int id) async {
    try {
      final response = await http.delete(Uri.parse('$itemsEndpoint/$id'));

      if (response.statusCode != 204) {
        throw Exception('Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al eliminar fruta: $e');
    }
  }
}
