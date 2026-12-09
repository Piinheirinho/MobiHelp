class Stop {
  final String id;
  final String name;
  final double? latitude;
  final double? longitude;
  final int wheelchairBoarding;
  final String municipality;

  const Stop({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.wheelchairBoarding,
    required this.municipality,
  });

  factory Stop.fromJson(Map<String, dynamic> json) {
    return Stop(
      id: json['stop_id'].toString(),
      name: json['stop_name'] ?? 'Paragem sem nome',
      latitude: double.tryParse(json['stop_lat'].toString()),
      longitude: double.tryParse(json['stop_lon'].toString()),
      wheelchairBoarding:
          int.tryParse(json['wheelchair_boarding'].toString()) ?? 0,
      municipality: json['municipality_name'] ?? '',
    );
  }

  String get accessibilityText {
    switch (wheelchairBoarding) {
      case 1:
        return 'Embarque acessível';
      case 2:
        return 'Embarque não acessível';
      default:
        return 'Acessibilidade desconhecida';
    }
  }
}
