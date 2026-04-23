import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Servicio para consumir la API de Accidentes de Tránsito de Tuluá
class AccidenteService {
  final Dio _dio = Dio();

  /// Obtiene todos los accidentes con limit=100000 para procesamiento masivo
  Future<List<Map<String, dynamic>>> fetchAccidentes() async {
    try {
      final baseUrl = dotenv.env['API_ACCIDENTES_URL'] ?? '';
      final response = await _dio.get(
        baseUrl,
        queryParameters: {'\$limit': 100000},
        options: Options(
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error al cargar accidentes: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Error de red al cargar accidentes: ${e.message}');
    }
  }
}
