/// Modelo que contiene las 4 estadísticas calculadas en el Isolate
class EstadisticasAccidentes {
  /// Distribución por clase de accidente (Choque, Atropello, Volcamiento, Otros)
  final Map<String, int> porClaseAccidente;

  /// Distribución por gravedad (Con muertos, Con heridos, Solo daños)
  final Map<String, int> porGravedad;

  /// Top 5 barrios con más accidentes
  final Map<String, int> topBarrios;

  /// Distribución por día de la semana
  final Map<String, int> porDiaSemana;

  /// Total de registros procesados
  final int totalRegistros;

  EstadisticasAccidentes({
    required this.porClaseAccidente,
    required this.porGravedad,
    required this.topBarrios,
    required this.porDiaSemana,
    required this.totalRegistros,
  });

  factory EstadisticasAccidentes.fromMap(Map<String, dynamic> map) {
    return EstadisticasAccidentes(
      porClaseAccidente: Map<String, int>.from(map['porClaseAccidente'] ?? {}),
      porGravedad: Map<String, int>.from(map['porGravedad'] ?? {}),
      topBarrios: Map<String, int>.from(map['topBarrios'] ?? {}),
      porDiaSemana: Map<String, int>.from(map['porDiaSemana'] ?? {}),
      totalRegistros: map['totalRegistros'] ?? 0,
    );
  }
}
