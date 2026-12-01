class Payment {
  const Payment({
    this.id,
    required this.patientId,
    required this.amount,
    this.isFullPayment = false,
    required this.paidAt,
    this.note,
  });

  final int? id;
  final int patientId;

  /// Whole Egyptian pounds.
  final int amount;
  final bool isFullPayment;
  final DateTime paidAt;
  final String? note;

  Payment copyWith({
    int? id,
    int? patientId,
    int? amount,
    bool? isFullPayment,
    DateTime? paidAt,
    String? note,
  }) {
    return Payment(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      amount: amount ?? this.amount,
      isFullPayment: isFullPayment ?? this.isFullPayment,
      paidAt: paidAt ?? this.paidAt,
      note: note ?? this.note,
    );
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'patient_id': patientId,
        'amount': amount,
        'is_full': isFullPayment ? 1 : 0,
        'paid_at': paidAt.millisecondsSinceEpoch,
        'note': note,
      };

  factory Payment.fromMap(Map<String, Object?> map) => Payment(
        id: map['id'] as int?,
        patientId: map['patient_id'] as int,
        amount: map['amount'] as int,
        isFullPayment: (map['is_full'] as int) == 1,
        paidAt: DateTime.fromMillisecondsSinceEpoch(map['paid_at'] as int),
        note: map['note'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      other is Payment &&
      other.id == id &&
      other.patientId == patientId &&
      other.amount == amount &&
      other.isFullPayment == isFullPayment &&
      other.paidAt == paidAt &&
      other.note == note;

  @override
  int get hashCode =>
      Object.hash(id, patientId, amount, isFullPayment, paidAt, note);
}

class PaymentDetails {
  const PaymentDetails({required this.payment, required this.patientName});

  final Payment payment;
  final String patientName;

  factory PaymentDetails.fromMap(Map<String, Object?> map) => PaymentDetails(
        payment: Payment.fromMap(map),
        patientName: map['patient_name'] as String,
      );
}

/// Total collected in the month that starts at [month].
class MonthTotal {
  const MonthTotal(this.month, this.total);

  final DateTime month;
  final int total;
}
