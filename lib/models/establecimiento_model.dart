/// Modelo que representa un Establecimiento de la API de Parqueadero
class Establecimiento {
  final int? id;
  final String nombre;
  final String nit;
  final String direccion;
  final String telefono;
  final String? logo;
  final String? estado;

  Establecimiento({
    this.id,
    required this.nombre,
    required this.nit,
    required this.direccion,
    required this.telefono,
    this.logo,
    this.estado,
  });

  factory Establecimiento.fromJson(Map<String, dynamic> json) {
    return Establecimiento(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
      nombre: json['nombre']?.toString() ?? '',
      nit: json['nit']?.toString() ?? '',
      direccion: json['direccion']?.toString() ?? '',
      telefono: json['telefono']?.toString() ?? '',
      logo: json['logo']?.toString(),
      estado: json['estado']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'nit': nit,
      'direccion': direccion,
      'telefono': telefono,
    };
  }

  String get fullLogoUrl {
    if (logo == null || logo!.isEmpty) {
      return 'https://via.placeholder.com/150';
    }
    // Si el nombre del logo ya viene con "http", lo devolvemos tal cual
    if (logo!.startsWith('http')) return logo!;

    // Importante: Verifica si la carpeta es /logos/ o /storage/
    // Según tu curl, la base es https://parking.visiontic.com.co
    return 'https://parking.visiontic.com.co/logos/$logo';
  }
}
