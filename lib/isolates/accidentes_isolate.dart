import 'dart:isolate';

/// Función de procesamiento que se ejecuta en un Isolate separado.
/// Recibe la lista completa de registros y calcula las 4 estadísticas.
Map<String, dynamic> procesarAccidentesEnIsolate(List<Map<String, dynamic>> registros) {
  final stopwatch = Stopwatch()..start();
  // ignore: avoid_print
  print('[Isolate] Iniciado — ${registros.length} registros recibidos');

  // 1. Distribución por clase de accidente
  final Map<String, int> porClaseAccidente = {};
  // 2. Distribución por gravedad
  final Map<String, int> porGravedad = {};
  // 3. Conteo por barrio (para top 5)
  final Map<String, int> porBarrio = {};
  // 4. Distribución por día de la semana
  final Map<String, int> porDiaSemana = {};

  for (final registro in registros) {
    // — Clase de accidente —
    final clase = (registro['clase_de_accidente']?.toString() ?? 'OTROS').toUpperCase();
    String claseNormalizada;
    if (clase.contains('CHOQUE')) {
      claseNormalizada = 'Choque';
    } else if (clase.contains('ATROPELLO')) {
      claseNormalizada = 'Atropello';
    } else if (clase.contains('VOLCAMIENTO')) {
      claseNormalizada = 'Volcamiento';
    } else if (clase.contains('CAIDA')) {
      claseNormalizada = 'Caída';
    } else {
      claseNormalizada = 'Otros';
    }
    porClaseAccidente[claseNormalizada] = (porClaseAccidente[claseNormalizada] ?? 0) + 1;

    // — Gravedad —
    final gravedad = (registro['gravedad_del_accidente']?.toString() ?? 'SOLO DAÑOS').toUpperCase();
    String gravedadNormalizada;
    if (gravedad.contains('MUERTO')) {
      gravedadNormalizada = 'Con muertos';
    } else if (gravedad.contains('HERIDO')) {
      gravedadNormalizada = 'Con heridos';
    } else {
      gravedadNormalizada = 'Solo daños';
    }
    porGravedad[gravedadNormalizada] = (porGravedad[gravedadNormalizada] ?? 0) + 1;

    // — Barrio —
    final barrio = registro['barrio_hecho']?.toString() ?? 'Sin información';
    if (barrio.isNotEmpty && barrio.toLowerCase() != 'no informa') {
      porBarrio[barrio] = (porBarrio[barrio] ?? 0) + 1;
    }

    // — Día de la semana —
    final dia = (registro['dia']?.toString() ?? '').toLowerCase();
    String diaNormalizado;
    switch (dia) {
      case 'lunes':
        diaNormalizado = 'Lunes';
        break;
      case 'martes':
        diaNormalizado = 'Martes';
        break;
      case 'miercoles':
      case 'miércoles':
        diaNormalizado = 'Miércoles';
        break;
      case 'jueves':
        diaNormalizado = 'Jueves';
        break;
      case 'viernes':
        diaNormalizado = 'Viernes';
        break;
      case 'sabado':
      case 'sábado':
        diaNormalizado = 'Sábado';
        break;
      case 'domingo':
        diaNormalizado = 'Domingo';
        break;
      default:
        diaNormalizado = 'Otro';
    }
    porDiaSemana[diaNormalizado] = (porDiaSemana[diaNormalizado] ?? 0) + 1;
  }

  // Top 5 barrios con más accidentes
  final sortedBarrios = porBarrio.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final top5Barrios = Map<String, int>.fromEntries(
    sortedBarrios.take(5),
  );

  stopwatch.stop();
  // ignore: avoid_print
  print('[Isolate] Completado en ${stopwatch.elapsedMilliseconds} ms');

  return {
    'porClaseAccidente': porClaseAccidente,
    'porGravedad': porGravedad,
    'topBarrios': top5Barrios,
    'porDiaSemana': porDiaSemana,
    'totalRegistros': registros.length,
  };
}

/// Ejecuta el procesamiento de accidentes en un Isolate separado
Future<Map<String, dynamic>> computarEstadisticas(
    List<Map<String, dynamic>> registros) async {
  return await Isolate.run(() => procesarAccidentesEnIsolate(registros));
}
