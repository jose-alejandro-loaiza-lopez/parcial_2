import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/establecimiento_model.dart';
import 'package:http_parser/http_parser.dart';

/// Servicio para el CRUD de Establecimientos de la API de Parqueadero
class EstablecimientoService {
  final Dio _dio = Dio();

  String get _baseUrl => dotenv.env['API_PARKING_URL'] ?? '';

  /// GET /establecimientos — Listar todos los establecimientos
  Future<List<Establecimiento>> fetchEstablecimientos() async {
    try {
      final response = await _dio.get('$_baseUrl/establecimientos');

      if (response.statusCode == 200) {
        final data = response.data;
        // La API puede devolver la lista directamente o dentro de un campo 'data'
        List<dynamic> list;
        if (data is List) {
          list = data;
        } else if (data is Map && data.containsKey('data')) {
          list = data['data'] as List;
        } else {
          list = [];
        }
        return list
            .map(
              (json) => Establecimiento.fromJson(json as Map<String, dynamic>),
            )
            .toList();
      } else {
        throw Exception(
          'Error al cargar establecimientos: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw Exception('Error de red: ${e.message}');
    }
  }

  /// GET /establecimientos/{id} — Ver un establecimiento
  Future<Establecimiento> fetchEstablecimiento(int id) async {
    try {
      final response = await _dio.get('$_baseUrl/establecimientos/$id');

      if (response.statusCode == 200) {
        final data = response.data;
        final json = data is Map && data.containsKey('data')
            ? data['data'] as Map<String, dynamic>
            : data as Map<String, dynamic>;
        return Establecimiento.fromJson(json);
      } else {
        throw Exception(
          'Error al cargar establecimiento: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw Exception('Error de red: ${e.message}');
    }
  }

  /// POST /establecimientos — Crear un establecimiento (multipart/form-data)
  Future<Establecimiento> createEstablecimiento({
    required String nombre,
    required String nit,
    required String direccion,
    required String telefono,
    String? logoPath,
  }) async {
    try {
      final formData = FormData.fromMap({
        'nombre': nombre,
        'nit': nit,
        'direccion': direccion,
        'telefono': telefono,
        if (logoPath != null)
          'logo': await MultipartFile.fromFile(logoPath, filename: 'logo.jpg'),
      });

      final response = await _dio.post(
        '$_baseUrl/establecimientos',
        data: formData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        final json = data is Map && data.containsKey('data')
            ? data['data'] as Map<String, dynamic>
            : data as Map<String, dynamic>;
        return Establecimiento.fromJson(json);
      } else {
        throw Exception('Error al crear: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Error de red: ${e.message}');
    }
  }

  /// POST /establecimientos/{id} con _method=PUT — Editar un establecimiento
  Future<Establecimiento> updateEstablecimiento({
    required int id,
    required String nombre,
    required String nit,
    required String direccion,
    required String telefono,
    String? logoPath,
  }) async {
    try {
      // 1. NOTA: He quitado '_method': 'PUT' porque tu OpenAPI
      // dice que el método real es POST.
      final Map<String, dynamic> formMap = {
        'nombre': nombre,
        'nit': nit,
        'direccion': direccion,
        'telefono': telefono,
      };

      if (logoPath != null) {
        formMap['logo'] = await MultipartFile.fromFile(
          logoPath,
          filename: 'logo.jpg',
          contentType: MediaType('image', 'jpeg'),
        );
      }

      final formData = FormData.fromMap(formMap);

      // 2. Usamos POST directamente a la ruta con ID
      final response = await _dio.post(
        '$_baseUrl/establecimiento-update/$id', // Sin slash al final
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
          headers: {'Accept': 'application/json'},
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        final json = data is Map && data.containsKey('data')
            ? data['data'] as Map<String, dynamic>
            : data as Map<String, dynamic>;
        return Establecimiento.fromJson(json);
      } else {
        throw Exception('Error al actualizar: ${response.statusCode}');
      }
    } on DioException catch (e) {
      // Si el servidor responde con error de validación (422), aquí verás qué campo falta
      final errorData = e.response?.data;
      throw Exception('Error de red: ${errorData ?? e.message}');
    }
  }

  /// DELETE /establecimientos/{id} — Eliminar un establecimiento
  Future<void> deleteEstablecimiento(int id) async {
    try {
      final response = await _dio.delete('$_baseUrl/establecimientos/$id');

      if (response.statusCode != 200) {
        throw Exception('Error al eliminar: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Error de red: ${e.message}');
    }
  }
}
