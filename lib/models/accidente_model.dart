/// Modelo que representa un accidente de tránsito de Tuluá
class Accidente {
  final String anio;
  final String fecha;
  final String dia;
  final String hora;
  final String area;
  final String direccionHecho;
  final String controlesTransito;
  final String barrioHecho;
  final String claseAccidente;
  final String claseServicio;
  final String gravedadAccidente;
  final String claseVehiculo;

  Accidente({
    required this.anio,
    required this.fecha,
    required this.dia,
    required this.hora,
    required this.area,
    required this.direccionHecho,
    required this.controlesTransito,
    required this.barrioHecho,
    required this.claseAccidente,
    required this.claseServicio,
    required this.gravedadAccidente,
    required this.claseVehiculo,
  });

  factory Accidente.fromJson(Map<String, dynamic> json) {
    return Accidente(
      anio: json['a_o']?.toString() ?? '',
      fecha: json['fecha']?.toString() ?? '',
      dia: json['dia']?.toString() ?? '',
      hora: json['hora']?.toString() ?? '',
      area: json['area']?.toString() ?? '',
      direccionHecho: json['direccion_hecho']?.toString() ?? '',
      controlesTransito: json['controles_de_transito']?.toString() ?? '',
      barrioHecho: json['barrio_hecho']?.toString() ?? '',
      claseAccidente: json['clase_de_accidente']?.toString() ?? '',
      claseServicio: json['clase_de_servicio']?.toString() ?? '',
      gravedadAccidente: json['gravedad_del_accidente']?.toString() ?? '',
      claseVehiculo: json['clase_de_vehiculo']?.toString() ?? '',
    );
  }
}
