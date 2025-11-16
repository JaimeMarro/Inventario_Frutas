// Modelo de una fruta
class Fruta {
  final int id;
  final String nombre;
  final String imagenURL;
  final double precio;
  final int existencia;

  Fruta({
    required this.id,
    required this.nombre,
    required this.imagenURL,
    required this.precio,
    required this.existencia,
  });

  // Convierte JSON a objeto Fruta
  factory Fruta.fromJson(Map<String, dynamic> json) {
    return Fruta(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      imagenURL: json['imagenURL'] as String,
      precio: (json['precio'] as num).toDouble(),
      existencia: json['existencia'] as int,
    );
  }

  // Convierte objeto Fruta a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'imagenURL': imagenURL,
      'precio': precio,
      'existencia': existencia,
    };
  }

  // Crea una copia con cambios
  Fruta copyWith({
    int? id,
    String? nombre,
    String? imagenURL,
    double? precio,
    int? existencia,
  }) {
    return Fruta(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      imagenURL: imagenURL ?? this.imagenURL,
      precio: precio ?? this.precio,
      existencia: existencia ?? this.existencia,
    );
  }

  @override
  String toString() {
    return 'Fruta(id: $id, nombre: $nombre, precio: \$$precio, existencia: $existencia)';
  }
}
