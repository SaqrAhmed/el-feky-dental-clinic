import 'dart:ui' show Color;

import '../models/models.dart';
import '../theme/app_theme.dart';
import 'clinic_services.dart';

/// Sample data: the four patients, appointments and payments that used to be
/// hardcoded in `main.dart`, now relative to [now]. Only inserted into an
/// empty database. Set `seedDemoData` to false in `main.dart` for real use.
class DemoSeed {
  DemoSeed._();

  static Future<bool> seedIfEmpty(ClinicServices s, DateTime now) async {
    if (await s.patients.count() > 0) return false;
    final treatments = {for (final t in await s.treatments.getAll()) t.name: t};
    int t(String name) => treatments[name]!.id!;

    DateTime at(int daysAgo, int hour, int minute) =>
        DateTime(now.year, now.month, now.day - daysAgo, hour, minute);

    Future<Patient> patient(
            String name, String phone, Color c, DateTime created) =>
        s.patients.insert(Patient(
            name: name,
            phone: phone,
            colorValue: c.toARGB32(),
            createdAt: created));

    final ahmed =
        await patient('أحمد محمود', '٠١٠١٢٣٤٥٦٧٨', AppColors.info, at(1, 9, 0));
    final sara = await patient(
        'سارة علي', '٠١١٢٣٤٥٦٧٨٩', AppColors.primary, at(2, 9, 0));
    final mahmoud = await patient(
        'محمود سمير', '٠١٢٣٤٥٦٧٨٩٠', AppColors.warning, at(3, 9, 0));
    final noha = await patient(
        'نهى أشرف', '٠١٥٢٣٤٥٦٧٨٩', const Color(0xFFA46DCA), at(4, 9, 0));

    Future<void> appt(Patient p, String treatment, DateTime when,
            AppointmentStatus status) =>
        s.appointments.insert(Appointment(
            patientId: p.id!,
            treatmentId: t(treatment),
            startAt: when,
            status: status));

    // Past visits, which drive "last visit".
    await appt(sara, 'تنظيف أسنان', at(3, 11, 0), AppointmentStatus.completed);
    await appt(
        mahmoud, 'كشف ومتابعة', at(4, 10, 0), AppointmentStatus.completed);
    await appt(noha, 'كشف ومتابعة', at(5, 12, 0), AppointmentStatus.completed);

    // Today.
    await appt(ahmed, 'كشف ومتابعة', at(0, 9, 30), AppointmentStatus.completed);
    await appt(sara, 'تنظيف أسنان', at(0, 10, 30), AppointmentStatus.waiting);
    await appt(mahmoud, 'حشو عصب', at(0, 12, 0), AppointmentStatus.waiting);
    await appt(
        noha, 'استشارة تقويم', at(0, 14, 30), AppointmentStatus.scheduled);

    Future<void> pay(Patient p, int amount, bool full, DateTime when) =>
        s.payments.insert(Payment(
            patientId: p.id!,
            amount: amount,
            isFullPayment: full,
            paidAt: when));

    // Today: 850 + 1000 = 1850.
    await pay(ahmed, 850, false, at(0, 9, 45));
    await pay(sara, 1000, true, at(0, 10, 50));
    // Earlier this month and previous months (totals 12400 / 18300 / 15950
    // when "now" is in the same month as day 21 - see tests).
    final monthStartDay = DateTime(now.year, now.month);
    DateTime inMonth(int monthsBack, int day) =>
        DateTime(monthStartDay.year, monthStartDay.month - monthsBack, day, 12);
    await pay(mahmoud, 3500, false, inMonth(0, 1));
    await pay(noha, 2550, false, inMonth(0, 1));
    await pay(sara, 4500, true, inMonth(0, 1));
    await pay(ahmed, 9300, true, inMonth(1, 12));
    await pay(sara, 9000, false, inMonth(1, 25));
    await pay(mahmoud, 8000, false, inMonth(2, 8));
    await pay(noha, 7950, true, inMonth(2, 22));
    return true;
  }
}
