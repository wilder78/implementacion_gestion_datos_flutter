class UserModel {
  final String idUsuario;  // ✅ String, no String?
  final String nombre;
  final String email;
  final int idEstado;
  final int idRol;
  final String? token;
  final Map<String, dynamic>? carrito;

  UserModel({
    required this.idUsuario,
    required this.nombre,
    required this.email,
    required this.idEstado,
    required this.idRol,
    this.token,
    this.carrito,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      // 🔧 IMPORTANTE: Convertir a String si viene como int
      idUsuario: json['idUsuario']?.toString() ?? '',
      nombre: json['nombre'] ?? '',
      email: json['email'] ?? '',
      idEstado: json['idEstado'] ?? 1,
      idRol: json['idRol'] ?? 4,
      token: json['token'],
      carrito: json['carrito'] is Map ? Map<String, dynamic>.from(json['carrito']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idUsuario': idUsuario,
      'nombre': nombre,
      'email': email,
      'idEstado': idEstado,
      'idRol': idRol,
      'token': token,
      'carrito': carrito,
    };
  }
}

// // lib/models/user_model.dart

// class UserModel {
//   // Cambiado a String si tu backend lo devuelve como UUID o String
//   final String idUsuario;
//   final String nombre;
//   final String email;
//   final int idEstado;
//   final int idRol;

//   // AÑADIDO: Campo para almacenar el Token de autenticación (JWT)
//   final String token;

//   UserModel({
//     required this.idUsuario,
//     required this.nombre,
//     required this.email,
//     required this.idEstado,
//     required this.idRol,
//     required this.token, // Requerido en el constructor
//   });

//   factory UserModel.fromJson(Map<String, dynamic> json) {
//     return UserModel(
//       // Se utiliza .toString() para asegurar compatibilidad si el backend envía el ID como int o String.
//       idUsuario: json["idUsuario"].toString(),
//       nombre: json["nombre"],
//       email: json["email"],
//       idEstado: json["idEstado"],
//       idRol: json["idRol"],
//       // AÑADIDO: Asegúrate de que el JSON de respuesta del login contenga este campo.
//       token: json["token"],
//     );
//   }
// }
