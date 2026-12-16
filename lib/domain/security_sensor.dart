class SecuritySensor {
  const SecuritySensor({
    required this.id,
    required this.title,
    required this.location,
    required this.value,
    required this.unit,
    required this.triggered,
  });

  final String id;
  final String title;
  final String location;
  final String value;
  final String unit;
  final bool triggered;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'location': location,
    'value': value,
    'unit': unit,
    'triggered': triggered,
  };

  factory SecuritySensor.fromJson(Map<String, Object?> json) {
    return SecuritySensor(
      id: json['id'] as String,
      title: json['title'] as String,
      location: json['location'] as String,
      value: json['value'] as String,
      unit: json['unit'] as String,
      triggered: json['triggered'] as bool,
    );
  }
}
