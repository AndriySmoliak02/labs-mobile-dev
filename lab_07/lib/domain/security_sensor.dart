class SecuritySensor {
  const SecuritySensor({
    required this.id,
    required this.title,
    required this.location,
    required this.value,
    required this.triggered,
  });

  final String id;
  final String title;
  final String location;
  final String value;
  final bool triggered;

  SecuritySensor copyWith({String? value, bool? triggered}) {
    return SecuritySensor(
      id: id,
      title: title,
      location: location,
      value: value ?? this.value,
      triggered: triggered ?? this.triggered,
    );
  }
}
