import 'package:el_feky_dental_clinic/app.dart';
import 'package:el_feky_dental_clinic/models/models.dart';
import 'package:el_feky_dental_clinic/widgets/tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_support.dart';

void main() {
  testApp('يعرض التطبيق لوحة عيادة الفقى عند التشغيل',
      (tester, services) async {
    await pumpApp(tester, services);

    expect(find.text('عيادة الفقى للأسنان'), findsOneWidget);
    expect(find.text('صباح الخير، د. إسلام'), findsOneWidget);
    expect(find.text('لديك ٤ مواعيد اليوم'), findsOneWidget);
  });

  testApp('ينتقل إلى صفحة المرضى من شريط التنقل', (tester, services) async {
    await pumpApp(tester, services);

    await tester.tap(find.text('المرضى'));
    await settle(tester);

    expect(find.text('آخر المرضى'), findsOneWidget);
    expect(find.text('ابحث عن مريض...'), findsOneWidget);
    expect(find.text('إضافة مريض جديد'), findsOneWidget);
  });

  testApp('يبحث عن مريض بالاسم', (tester, services) async {
    await pumpApp(tester, services);
    await tester.tap(find.text('المرضى'));
    await settle(tester);

    await tester.enterText(find.byType(TextField).first, 'سارة');
    await settle(tester);

    expect(find.text('سارة علي'), findsOneWidget);
    expect(find.text('أحمد محمود'), findsNothing);
  });

  testApp('يضيف مريضًا بعد إغلاق نموذج الإضافة', (tester, services) async {
    await pumpApp(tester, services);
    await tester.tap(find.text('المرضى'));
    await settle(tester);

    await tester.tap(find.text('إضافة مريض جديد'));
    await settle(tester);

    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.at(0), 'منى خالد');
    await tester.enterText(dialogFields.at(1), '٠١٠٠٠٠٠٠٠٠٠');
    await tester.tap(find.text('حفظ'));
    await settle(tester);

    expect(find.text('منى خالد'), findsOneWidget);
    expect(find.text('أضيف الآن • ٠١٠٠٠٠٠٠٠٠٠'), findsOneWidget);
    expect(find.text('تمت إضافة المريض بنجاح'), findsOneWidget);
    // It really reached the database.
    final saved = await tester.runAsync(() => services.patients.search());
    expect(saved!.map((i) => i.patient.name), contains('منى خالد'));
  });

  testApp('يفتح نموذج إضافة موعد', (tester, services) async {
    await pumpApp(tester, services);

    await tester.tap(find.text('موعد جديد'));
    await settle(tester);

    expect(find.text('إضافة موعد جديد'), findsOneWidget);
    expect(find.text('اختر المريض'), findsOneWidget);
    expect(find.text('اختر وقت الموعد'), findsOneWidget);
    expect(find.text('حفظ الموعد'), findsOneWidget);
  });

  testApp('يسجل دفعة جزئية ويحدث تحصيلات اليوم', (tester, services) async {
    await pumpApp(tester, services);

    expect(find.text('1850 ج.م'), findsOneWidget);
    await tester.tap(find.text('تسجيل دفعة مريض'));
    await settle(tester);
    // The payment must be for a registered patient, so use one from the
    // list (the old test typed an unregistered name).
    await tester.enterText(find.byType(TextField).at(0), 'سارة علي');
    await tester.enterText(find.byType(TextField).at(1), '200');
    await tester.tap(find.text('حفظ الدفعة'));
    await settle(tester);

    expect(find.text('2050 ج.م'), findsOneWidget);
    expect(find.text('12600 ج.م'), findsWidgets);
  });

  testApp('يرفض دفعة لمريض غير مسجل', (tester, services) async {
    await pumpApp(tester, services);

    await tester.tap(find.text('تسجيل دفعة مريض'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(0), 'شخص غير مسجل');
    await tester.enterText(find.byType(TextField).at(1), '200');
    await tester.tap(find.text('حفظ الدفعة'));
    await settle(tester);

    expect(find.text('اختر مريضًا مسجلًا من القائمة'), findsOneWidget);
    expect(find.text('1850 ج.م'), findsOneWidget);
  });

  testApp('يعرض صفحة التقارير والمالية', (tester, services) async {
    await pumpApp(tester, services);

    await tester.tap(find.text('التقارير'));
    await settle(tester);

    expect(find.text('تحصيلات نوفمبر'), findsOneWidget);
    expect(find.text('مقارنة التحصيلات'), findsOneWidget);
    expect(find.text('ملخص العمل'), findsOneWidget);
  });

  testApp('يعدل ويحذف مريضًا من صفحة المرضى', (tester, services) async {
    await pumpApp(tester, services);
    await tester.tap(find.text('المرضى'));
    await settle(tester);

    await tester.tap(find.text('أحمد محمود'));
    await settle(tester);
    await tester.tap(find.text('تعديل'));
    await settle(tester);

    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.at(0), 'أحمد محمود سالم');
    await tester.tap(find.text('حفظ'));
    await settle(tester);

    expect(find.text('أحمد محمود سالم'), findsOneWidget);

    await tester.tap(find.text('أحمد محمود سالم'));
    await settle(tester);
    await tester.tap(find.text('حذف'));
    await settle(tester);
    await tester.tap(find.text('حذف').last);
    await settle(tester);

    expect(find.text('أحمد محمود سالم'), findsNothing);
  });

  testApp('يضيف موعدًا جديدًا ويظهر في جدول اليوم', (tester, services) async {
    await pumpApp(tester, services);
    expect(find.text('لديك ٤ مواعيد اليوم'), findsOneWidget);

    await tester.tap(find.text('موعد جديد'));
    await settle(tester);

    await tester.tap(find.byType(DropdownButtonFormField<int>).first);
    await settle(tester);
    await tester.tap(find.text('نهى أشرف').last);
    await settle(tester);

    await tester.tap(find.text('اختر وقت الموعد'));
    await settle(tester);
    await tester.tap(find.text('حسنًا'));
    await settle(tester);

    await tester.tap(find.text('حفظ الموعد'));
    await settle(tester);

    expect(find.text('تم حفظ موعد نهى أشرف بنجاح'), findsOneWidget);
    expect(find.text('لديك ٥ مواعيد اليوم'), findsOneWidget);
  });

  testApp('يطلب اختيار المريض والوقت قبل حفظ الموعد', (tester, services) async {
    await pumpApp(tester, services);

    await tester.tap(find.text('موعد جديد'));
    await settle(tester);
    await tester.tap(find.text('حفظ الموعد'));
    await settle(tester);

    expect(find.text('اختر المريض أولًا'), findsOneWidget);
    expect(find.text('لديك ٤ مواعيد اليوم'), findsOneWidget);
  });

  testApp('شريط الأيام يفلتر المواعيد حسب اليوم المختار',
      (tester, services) async {
    // A single appointment tomorrow (Sunday 22 Nov), none on Friday 20 Nov.
    final sara = (await tester.runAsync(() => services.patients.search()))!
        .firstWhere((i) => i.patient.name == 'سارة علي')
        .patient;
    final treatment =
        (await tester.runAsync(() => services.treatments.getAll()))!.first;
    await tester.runAsync(() => services.appointments.insert(Appointment(
          patientId: sara.id!,
          treatmentId: treatment.id!,
          startAt: DateTime(2026, 11, 22, 16, 0),
        )));

    await pumpApp(tester, services);
    await tester.tap(find.text('المواعيد'));
    await settle(tester);

    // Header comes from the selected day, not a hardcoded string.
    expect(find.text('مواعيد السبت، ٢١ نوفمبر'), findsOneWidget);
    expect(find.text('٤ مواعيد'), findsOneWidget);
    expect(find.text('أحمد محمود'), findsOneWidget);

    await tester.tap(find.byKey(DateStrip.keyFor(DateTime(2026, 11, 22))));
    await settle(tester);
    expect(find.text('مواعيد الأحد، ٢٢ نوفمبر'), findsOneWidget);
    expect(find.text('موعد واحد'), findsOneWidget);
    expect(find.text('أحمد محمود'), findsNothing);
    expect(find.text('سارة علي'), findsOneWidget);
    expect(find.text('٠٤:٠٠ م'), findsOneWidget);

    await tester.tap(find.byKey(DateStrip.keyFor(DateTime(2026, 11, 20))));
    await settle(tester);
    expect(find.text('مواعيد الجمعة، ٢٠ نوفمبر'), findsOneWidget);
    expect(find.text('لا توجد مواعيد في هذا اليوم'), findsOneWidget);
  });

  testApp('لوحة التحكم تعرض أرقامًا محسوبة من قاعدة البيانات',
      (tester, services) async {
    await pumpApp(tester, services);

    expect(find.text('1850 ج.م'), findsOneWidget); // today
    expect(find.text('12400 ج.م'), findsWidgets); // this month
    // waiting = 2, completed = 1, new this month = 4 (from seed)
    await tester.scrollUntilVisible(find.text('في الانتظار'), 200);
    expect(find.text('٢'), findsOneWidget);
    expect(find.text('١'), findsOneWidget);
  });

  testApp('تعرض الحالات الفارغة عند عدم وجود بيانات', seed: false,
      (tester, services) async {
    await pumpApp(tester, services);

    expect(find.text('لا توجد مواعيد اليوم'), findsWidgets);
    await tester.scrollUntilVisible(find.text('لا توجد دفعات اليوم'), 200);
    expect(find.text('لا توجد دفعات اليوم'), findsOneWidget);

    await tester.tap(find.text('المرضى'));
    await settle(tester);
    expect(find.text('لا يوجد مرضى بعد'), findsOneWidget);

    await tester.tap(find.text('المواعيد'));
    await settle(tester);
    expect(find.text('لا توجد مواعيد في هذا اليوم'), findsOneWidget);

    await tester.tap(find.text('التقارير'));
    await settle(tester);
    expect(find.text('لا توجد تحصيلات مسجلة بعد'), findsOneWidget);
  });

  testApp('يعرض مؤشر تحميل قبل وصول البيانات', (tester, services) async {
    await tester.pumpWidget(ElFekyClinicApp(services: services));
    expect(find.byType(CircularProgressIndicator), findsWidgets);
    await settle(tester);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testApp('يمكن الوصول إلى الملف الشخصي وحفظ عنوان العيادة',
      (tester, services) async {
    await pumpApp(tester, services);

    await tester.tap(find.byTooltip('الملف الشخصي'));
    await settle(tester);
    expect(find.text('د. إسلام الفقى'), findsOneWidget);

    // Unavailable settings say so clearly.
    await tester.tap(find.text('التنبيهات والتذكير'));
    await settle(tester);
    expect(find.text('هذه الميزة غير متاحة بعد وستضاف في تحديث قادم.'),
        findsOneWidget);
    await tester.tap(find.text('حسنًا'));
    await settle(tester);

    // The address works and is stored.
    await tester.tap(find.text('عنوان العيادة'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'الجيزة، شارع الهرم');
    await tester.tap(find.text('حفظ'));
    await settle(tester);
    expect(find.text('الجيزة، شارع الهرم'), findsOneWidget);
  });
}
