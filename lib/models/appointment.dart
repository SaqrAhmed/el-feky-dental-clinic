enum AppointmentStatus {
  scheduled('محجوز'),
  waiting('في الانتظار'),
  completed('مكتمل'),
  cancelled('ملغي');

  const AppointmentStatus(this.label);

  final String label;

  static AppointmentStatus parse(String? value) => AppointmentStatus.values
      .firstWhere((s) => s.name == value, orElse: () => scheduled);
}

class Appointment {
  const Appointment({
    this.id,
    required this.patientId,
    required this.treatmentId,
    required this.startAt,
    this.status = AppointmentStatus.scheduled,
    this.notes,
  });

  final int? id;
  final int patientId;
  final int treatmentId;
  final DateTime startAt;
  final AppointmentStatus status;
  final String? notes;

  Appointment copyWith({
    int? id,
    int? patientId,
    int? treatmentId,
    DateTime? startAt,
    AppointmentStatus? status,
    String? notes,
  }) {
    return Appointment(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      treatmentId: treatmentId ?? this.treatmentId,
      startAt: startAt ?? this.startAt,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'patient_id': patientId,
        'treatment_id': treatmentId,
        'start_at': startAt.millisecondsSinceEpoch,
        'status': status.name,
        'notes': notes,
      };

  factory Appointment.fromMap(Map<String, Object?> map) => Appointment(
        id: map['id'] as int?,
        patientId: map['patient_id'] as int,
        treatmentId: map['treatment_id'] as int,
        startAt: DateTime.fromMillisecondsSinceEpoch(map['start_at'] as int),
        status: AppointmentStatus.parse(map['status'] as String?),
        notes: map['notes'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      other is Appointment &&
      other.id == id &&
      other.patientId == patientId &&
      other.treatmentId == treatmentId &&
      other.startAt == startAt &&
      other.status == status &&
      other.notes == notes;

  @override
  int get hashCode =>
      Object.hash(id, patientId, treatmentId, startAt, status, notes);
}

/// An appointment joined with the patient and treatment it refers to.
class AppointmentDetails {
  const AppointmentDetails({
    required this.appointment,
    required this.patientName,
    required this.patientColorValue,
    required this.treatmentName,
  });

  final Appointment appointment;
  final String patientName;
  final int patientColorValue;
  final String treatmentName;

  factory AppointmentDetails.fromMap(Map<String, Object?> map) =>
      AppointmentDetails(
        appointment: Appointment.fromMap(map),
        patientName: map['patient_name'] as String,
        patientColorValue: map['patient_color'] as int,
        treatmentName: map['treatment_name'] as String,
      );
}
