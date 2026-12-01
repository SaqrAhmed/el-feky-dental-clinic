class Patient {
  const Patient({
    this.id,
    required this.name,
    this.phone,
    required this.colorValue,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String? phone;

  /// ARGB value of the avatar/accent color.
  final int colorValue;
  final DateTime createdAt;

  String get initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part.substring(0, 1))
      .join();

  Patient copyWith({
    int? id,
    String? name,
    String? phone,
    bool clearPhone = false,
    int? colorValue,
    DateTime? createdAt,
  }) {
    return Patient(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: clearPhone ? null : (phone ?? this.phone),
      colorValue: colorValue ?? this.colorValue,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'phone': phone,
        'color': colorValue,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory Patient.fromMap(Map<String, Object?> map) => Patient(
        id: map['id'] as int?,
        name: map['name'] as String,
        phone: map['phone'] as String?,
        colorValue: map['color'] as int,
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      );

  @override
  bool operator ==(Object other) =>
      other is Patient &&
      other.id == id &&
      other.name == name &&
      other.phone == phone &&
      other.colorValue == colorValue &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, name, phone, colorValue, createdAt);
}

/// A patient together with the date of their last completed visit.
class PatientListItem {
  const PatientListItem(this.patient, this.lastVisit);

  final Patient patient;
  final DateTime? lastVisit;
}
