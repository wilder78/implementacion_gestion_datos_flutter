// lib/services/order_service.dart
import 'package:dio/dio.dart';
import '../models/order_item.dart';

class OrderService {
  final Dio _dio;

  OrderService(this._dio);

  Future<Map<String, dynamic>> crearOrden({
    required int idUsuario,
    required double subtotal,
    required double impuesto,
    required double total,
    required List<OrderItem> items,
  }) async {
    try {
      final data = {
        'idUsuario': idUsuario,
        'subtotal': subtotal,
        'impuesto': impuesto,
        'total': total,
        'items': items.map((item) => item.toJson()).toList(),
      };

      final response = await _dio.post('/orders', data: data);

      return response.data;
    } on DioException catch (e) {
      throw Exception('Error al crear orden: ${e.response?.data ?? e.message}');
    } catch (e) {
      throw Exception('Error inesperado: $e');
    }
  }
}


// // lib/services/order_service.dart
// import 'package:dio/dio.dart';
// import 'dart:convert';
// import '../models/order_item.dart';

// class OrderService {
//   final Dio _dio;

//   OrderService(this._dio);

//   Future<Map<String, dynamic>> crearOrden({
//     required int idUsuario,
//     required double subtotal,
//     required double impuesto,
//     required double total,
//     required List<OrderItem> items,
//   }) async {
//     try {
//       final data = {
//         'idUsuario': idUsuario,
//         'subtotal': subtotal,
//         'impuesto': impuesto,
//         'total': total,
//         'items': items.map((item) => item.toJson()).toList(),
//       };

//       print('📤 Enviando orden al servidor:');
//       print(jsonEncode(data));

//       final response = await _dio.post(
//         '/orders',
//         data: data,
//       );

//       print('✅ Respuesta exitosa del servidor:');
//       print(jsonEncode(response.data));

//       return response.data;
      
//     } on DioException catch (e) {
//       print('❌ Error DioException al crear orden:');
//       print('Status Code: ${e.response?.statusCode}');
//       print('Response Data: ${e.response?.data}');
//       print('Error Message: ${e.message}');
//       print('Error Type: ${e.type}');
      
//       throw Exception('Error al crear orden: ${e.response?.data ?? e.message}');
//     } catch (e) {
//       print('❌ Error general al crear orden: $e');
//       throw Exception('Error inesperado: $e');
//     }
//   }
// }