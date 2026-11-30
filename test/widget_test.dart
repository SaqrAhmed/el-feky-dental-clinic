import 'package:el_feky_dental_clinic/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('يعرض التطبيق لوحة عيادة الفقى عند التشغيل', (tester) async {
    await tester.pumpWidget(const ElFekyClinicApp());

    expect(find.text('عيادة الفقى للأسنان'), findsOneWidget);
    expect(find.text('صباح الخير، د. إسلام'), findsOneWidget);
    expect(find.text('لديك ٤ مواعيد اليوم'), findsOneWidget);
  });

  testWidgets('ينتقل إلى صفحة المرضى من شريط التنقل', (tester) async {
    await tester.pumpWidget(const ElFekyClinicApp());

    await tester.tap(find.text('المرضى'));
    await tester.pumpAndSettle();

    expect(find.text('آخر المرضى'), findsOneWidget);
    expect(find.text('ابحث عن مريض...'), findsOneWidget);
    expect(find.text('إضافة مريض جديد'), findsOneWidget);
  });

  testWidgets('يبحث عن مريض بالاسم', (tester) async {
    await tester.pumpWidget(const ElFekyClinicApp());
    await tester.tap(find.text('المرضى'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'سارة');
    await tester.pumpAndSettle();

    expect(find.text('سارة علي'), findsOneWidget);
    expect(find.text('أحمد محمود'), findsNothing);
  });

  testWidgets('يضيف مريضًا بعد إغلاق نموذج الإضافة', (tester) async {
    await tester.pumpWidget(const ElFekyClinicApp());
    await tester.tap(find.text('المرضى'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة مريض جديد'));
    await tester.pumpAndSettle();

    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.at(0), 'منى خالد');
    await tester.enterText(dialogFields.at(1), '٠١٠٠٠٠٠٠٠٠٠');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('منى خالد'), findsOneWidget);
    expect(find.text('أضيف الآن • ٠١٠٠٠٠٠٠٠٠٠'), findsOneWidget);
    expect(find.text('تمت إضافة المريض بنجاح'), findsOneWidget);
  });

  testWidgets('يفتح نموذج إضافة موعد', (tester) async {
    await tester.pumpWidget(const ElFekyClinicApp());

    await tester.tap(find.text('موعد جديد'));
    await tester.pumpAndSettle();

    expect(find.text('إضافة موعد جديد'), findsOneWidget);
    expect(find.text('اختر المريض'), findsOneWidget);
    expect(find.text('اختر وقت الموعد'), findsOneWidget);
    expect(find.text('حفظ الموعد'), findsOneWidget);
  });

  testWidgets('يسجل دفعة جزئية ويحدث تحصيلات اليوم', (tester) async {
    await tester.pumpWidget(const ElFekyClinicApp());

    expect(find.text('1850 ج.م'), findsOneWidget);
    await tester.tap(find.text('تسجيل دفعة مريض'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'منى خالد');
    await tester.enterText(find.byType(TextField).at(1), '200');
    await tester.tap(find.text('حفظ الدفعة'));
    await tester.pumpAndSettle();

    expect(find.text('2050 ج.م'), findsOneWidget);
  });

  testWidgets('يعرض صفحة التقارير والمالية', (tester) async {
    await tester.pumpWidget(const ElFekyClinicApp());

    await tester.tap(find.text('التقارير'));
    await tester.pumpAndSettle();

    expect(find.text('تحصيلات نوفمبر'), findsOneWidget);
    expect(find.text('مقارنة التحصيلات'), findsOneWidget);
    expect(find.text('ملخص العمل'), findsOneWidget);
  });

  testWidgets('يعدل ويحذف مريضًا من صفحة المرضى', (tester) async {
    await tester.pumpWidget(const ElFekyClinicApp());
    await tester.tap(find.text('المرضى'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('أحمد محمود'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تعديل'));
    await tester.pumpAndSettle();

    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.at(0), 'أحمد محمود سالم');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('أحمد محمود سالم'), findsOneWidget);

    await tester.tap(find.text('أحمد محمود سالم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف').last);
    await tester.pumpAndSettle();

    expect(find.text('أحمد محمود سالم'), findsNothing);
  });
}
