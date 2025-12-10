// lib/models/order_item.dart
class Product {
  final String idProducto;
  final String nombre;
  final String descripcion;
  final String modeloMoto;
  final String marca;
  final String marcaRepuesto;
  final String tipoProducto;
  final double precioVenta;
  final String imagen;
  final int stock;
  final String detalles;
  final String medidaEstandar;
  final String estado;

  Product({
    required this.idProducto,
    required this.nombre,
    required this.descripcion,
    required this.modeloMoto,
    required this.marca,
    required this.marcaRepuesto,
    required this.tipoProducto,
    required this.precioVenta,
    required this.imagen,
    required this.stock,
    required this.detalles,
    required this.medidaEstandar,
    required this.estado,
  });

  // --------------------------------------------------------
  // CONSTRUCTOR DESDE JSON
  // --------------------------------------------------------
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      idProducto: json['idProducto'] ?? '',
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
      modeloMoto: json['modeloMoto'] ?? '',
      marca: json['marca'] ?? '',
      marcaRepuesto: json['marcaRepuesto'] ?? '',
      tipoProducto: json['tipoProducto'] ?? '',
      precioVenta: (json['precioVenta'] is num)
          ? (json['precioVenta'] as num).toDouble()
          : double.tryParse(json['precioVenta'].toString()) ?? 0.0,
      imagen: json['imagen'] ?? '',
      stock: json['stock'] is int
          ? json['stock']
          : int.tryParse(json['stock'].toString()) ?? 0,
      detalles: json['detalles'] ?? '',
      medidaEstandar: json['medidaEstandar'] ?? '',
      estado: json['estado'] ?? '',
    );
  }

  // --------------------------------------------------------
  // CONVERTIR A JSON
  // --------------------------------------------------------
  Map<String, dynamic> toJson() {
    return {
      'idProducto': idProducto,
      'nombre': nombre,
      'descripcion': descripcion,
      'modeloMoto': modeloMoto,
      'marca': marca,
      'marcaRepuesto': marcaRepuesto,
      'tipoProducto': tipoProducto,
      'precioVenta': precioVenta,
      'imagen': imagen,
      'stock': stock,
      'detalles': detalles,
      'medidaEstandar': medidaEstandar,
      'estado': estado,
    };
  }
}
