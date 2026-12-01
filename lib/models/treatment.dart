class Treatment {
  const Treatment({this.id, required this.name});

  final int? id;
  final String name;

  Map<String, Object?> toMap() => {if (id != null) 'id': id, 'name': name};

  factory Treatment.fromMap(Map<String, Object?> map) =>
      Treatment(id: map['id'] as int?, name: map['name'] as String);

  @override
  bool operator ==(Object other) =>
      other is Treatment && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}
