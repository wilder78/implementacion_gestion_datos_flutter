class UserModel {
  final int idUsuario;
  final String nombre;
  final String email;
  final int idEstado;
  final int idRol;

  UserModel({
    required this.idUsuario,
    required this.nombre,
    required this.email,
    required this.idEstado,
    required this.idRol,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      idUsuario: json["idUsuario"],
      nombre: json["nombre"],
      email: json["email"],
      idEstado: json["idEstado"],
      idRol: json["idRol"],
    );
  }
}
