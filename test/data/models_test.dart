import 'package:el_feky_dental_clinic/models/models.dart';
import 'package:el_feky_dental_clinic/utils/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Patient', () {
    test('round-trips through a map', () {
      final p = Patient(
        id: 3,
        name: 'سارة علي',
        phone: '0111',
        colorValue: 0xFF0F5C63,
        createdAt: DateTime(2026, 11, 1, 9),
      );
      expect(Patient.fromMap(p.toMap()), p);
    });

    test('initials use the first letters of the first two words', () {
      final p = Patient(
          name: 'أحمد  محمود سالم', colorValue: 1, createdAt: DateTime(2026));
      expect(p.initials, 'أم');
    });

    test('copyWith can clear the phone', () {
      final p = Patient(
          name: 'x', phone: '1', colorValue: 1, createdAt: DateTime(2026));
      expect(p.copyWith(clearPhone: true).phone, isNull);
      expect(p.copyWith(name: 'y').phone, '1');
    });
  });

  group('Appointment', () {
    test('keeps the full date and time', () {
      final a = Appointment(
        id: 1,
        patientId: 2,
        treatmentId: 3,
        startAt: DateTime(2026, 11, 22, 16, 45),
        status: AppointmentStatus.waiting,
        notes: 'n',
      );
      final back = Appointment.fromMap(a.toMap());
      expect(back, a);
      expect(back.startAt, DateTime(2026, 11, 22, 16, 45));
    });

    test('unknown status falls back to scheduled', () {
      expect(AppointmentStatus.parse('nonsense'), AppointmentStatus.scheduled);
      expect(AppointmentStatus.parse(null), AppointmentStatus.scheduled);
    });
  });

  group('Payment', () {
    test('round-trips through a map', () {
      final p = Payment(
        id: 1,
        patientId: 2,
        amount: 850,
        isFullPayment: true,
        paidAt: DateTime(2026, 11, 21, 9, 45),
        note: 'x',
      );
      expect(Payment.fromMap(p.toMap()), p);
    });
  });

  group('Treatment', () {
    test('round-trips through a map', () {
      const t = Treatment(id: 1, name: 'حشو عصب');
      expect(Treatment.fromMap(t.toMap()), t);
    });
  });

  group('format', () {
    test('arabic digits and back', () {
      expect(arabicDigits('٠٩:30 12'), '٠٩:٣٠ ١٢');
      expect(latinDigits('٠١٢٣٤٥٦٧٨٩'), '0123456789');
    });

    test('time', () {
      expect(formatTime(DateTime(2026, 1, 1, 9, 30)), '٠٩:٣٠ ص');
      expect(formatTime(DateTime(2026, 1, 1, 0, 5)), '١٢:٠٥ ص');
      expect(formatTime(DateTime(2026, 1, 1, 14, 30)), '٠٢:٣٠ م');
      expect(formatTime(DateTime(2026, 1, 1, 12, 0)), '١٢:٠٠ م');
    });

    test('date labels', () {
      // 21 Nov 2026 is a Saturday.
      expect(formatDayLabel(DateTime(2026, 11, 21)), 'السبت، ٢١ نوفمبر');
      expect(formatMonthYear(DateTime(2026, 11, 1)), 'نوفمبر ٢٠٢٦');
    });

    test('day helpers handle month overflow', () {
      expect(nextDay(DateTime(2026, 11, 30)), DateTime(2026, 12, 1));
      expect(nextMonth(DateTime(2026, 12, 15)), DateTime(2027, 1));
    });

    test('appointment count phrases', () {
      expect(appointmentCountPhrase(0), 'لا توجد مواعيد');
      expect(appointmentCountPhrase(1), 'موعد واحد');
      expect(appointmentCountPhrase(2), 'موعدان');
      expect(appointmentCountPhrase(4), '٤ مواعيد');
      expect(appointmentCountPhrase(12), '١٢ موعدًا');
    });
  });
}
