import 'package:flutter/material.dart';

import '../data/clinic_scope.dart';
import '../data/clinic_services.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/appointment_actions.dart';
import '../widgets/async_body.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';
import '../widgets/tiles.dart';

class _DashboardData {
  const _DashboardData(this.summary, this.appointments, this.payments);

  final ClinicSummary summary;
  final List<AppointmentDetails> appointments;
  final List<PaymentDetails> payments;
}

String _todayPhrase(int n) {
  if (n == 0) return 'لا توجد مواعيد اليوم';
  if (n == 1) return 'لديك موعد واحد اليوم';
  if (n == 2) return 'لديك موعدان اليوم';
  return 'لديك ${appointmentCountPhrase(n)} اليوم';
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.onShowAllAppointments});

  final VoidCallback onShowAllAppointments;

  @override
  Widget build(BuildContext context) {
    return AsyncBody<_DashboardData>(
      load: (s) async {
        final today = s.now();
        return _DashboardData(
          await s.loadSummary(),
          await s.appointments.forDay(today),
          await s.payments.forDay(today),
        );
      },
      builder: (context, data) => _DashboardView(
        data: data,
        onShowAll: onShowAllAppointments,
      ),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView({required this.data, required this.onShowAll});

  final _DashboardData data;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final services = ClinicScope.of(context);
    final now = services.now();
    final summary = data.summary;
    final theme = Theme.of(context);
    final greeting = now.hour < 12 ? 'صباح الخير' : 'مساء الخير';

    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, AppSpacing.md, AppSpacing.page, 104),
      children: [
        Text('$greeting، د. إسلام',
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 24)),
        const SizedBox(height: 5),
        Text(formatFullDate(now), style: theme.textTheme.bodySmall),
        const SizedBox(height: 22),
        GradientCard(
          child: Row(children: [
            const CircleAvatar(
              radius: 25,
              backgroundColor: Color(0xFF2B7F86),
              child: Icon(Icons.calendar_month_rounded, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_todayPhrase(summary.todayCount),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 5),
                  const Text('تابع جدول اليوم من مكان واحد',
                      style: TextStyle(color: AppColors.onDarkMuted)),
                ],
              ),
            ),
          ]),
        ),
        const SizedBox(height: AppSpacing.xxl),
        const SectionTitle('التحصيلات'),
        const SizedBox(height: AppSpacing.md),
        GradientCard(
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            Expanded(
                child: _MoneyTotal(
                    label: 'تحصيلات اليوم', amount: summary.todayTotal)),
            Container(width: 1, height: 52, color: Colors.white24),
            Expanded(
                child: _MoneyTotal(
                    label: 'تحصيلات الشهر', amount: summary.monthTotal)),
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: () => showPaymentSheet(context),
          icon: const Icon(Icons.payments_outlined),
          label: const Text('تسجيل دفعة مريض'),
        ),
        const SizedBox(height: AppSpacing.xxl),
        const SectionTitle('ملخص اليوم'),
        const SizedBox(height: AppSpacing.md),
        Row(children: [
          Expanded(
            child: MetricCard(
                value: arabicDigits(summary.todayCount),
                label: 'مواعيد اليوم',
                icon: Icons.calendar_today_rounded,
                color: AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: MetricCard(
                value: arabicDigits(summary.newPatientsThisMonth),
                label: 'مرضى جدد هذا الشهر',
                icon: Icons.person_add_alt_1_rounded,
                color: AppColors.info),
          ),
        ]),
        const SizedBox(height: AppSpacing.md),
        Row(children: [
          Expanded(
            child: MetricCard(
                value: arabicDigits(summary.waiting),
                label: 'في الانتظار',
                icon: Icons.hourglass_top_rounded,
                color: AppColors.warning),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: MetricCard(
                value: arabicDigits(summary.completed),
                label: 'زيارات مكتملة',
                icon: Icons.check_circle_outline_rounded,
                color: AppColors.success),
          ),
        ]),
        const SizedBox(height: 26),
        SectionTitle('دفعات اليوم',
            trailing: Text(
                data.payments.isEmpty
                    ? ''
                    : '${arabicDigits(data.payments.length)} عمليات',
                style: theme.textTheme.bodySmall)),
        const SizedBox(height: AppSpacing.sm),
        if (data.payments.isEmpty)
          const EmptyState(
            icon: Icons.payments_outlined,
            title: 'لا توجد دفعات اليوم',
            subtitle: 'ستظهر هنا الدفعات التي تسجلها',
          )
        else
          for (final payment in data.payments)
            PaymentTile(
              details: payment,
              onEdit: () => showPaymentSheet(context, existing: payment),
              onDelete: () => _deletePayment(context, payment),
            ),
        const SizedBox(height: AppSpacing.lg + 2),
        const SectionTitle('سجل التحصيل الشهري'),
        const SizedBox(height: AppSpacing.sm),
        for (final month in summary.monthly.reversed)
          _MonthTile(
            month: month,
            isCurrent:
                month.month.month == now.month && month.month.year == now.year,
          ),
        const SizedBox(height: 26),
        SectionTitle('مواعيد اليوم',
            trailing: TextButton(
                onPressed: onShowAll, child: const Text('عرض الكل'))),
        if (data.appointments.isEmpty)
          const EmptyState(
            icon: Icons.event_available_outlined,
            title: 'لا توجد مواعيد اليوم',
            subtitle: 'اضغط "موعد جديد" لإضافة موعد',
          )
        else
          for (final a in data.appointments.take(3))
            AppointmentTile(
              details: a,
              onAction: (action) => handleAppointmentAction(context, a, action),
            ),
      ],
    );
  }

  Future<void> _deletePayment(BuildContext context, PaymentDetails p) async {
    final services = ClinicScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirmDialog(
      context,
      title: 'حذف الدفعة',
      message:
          'هل تريد حذف دفعة ${p.patientName} بقيمة ${formatMoney(p.payment.amount)}؟',
    );
    if (!ok) return;
    await services.run(() => services.payments.delete(p.payment.id!));
    showSnack(messenger, 'تم حذف الدفعة');
  }
}

class _MoneyTotal extends StatelessWidget {
  const _MoneyTotal({required this.label, required this.amount});

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.onDarkMuted)),
        const SizedBox(height: 6),
        Text(formatMoney(amount),
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Colors.white)),
      ]);
}

class _MonthTile extends StatelessWidget {
  const _MonthTile({required this.month, required this.isCurrent});

  final MonthTotal month;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Card(
          color: isCurrent ? AppColors.tint : AppColors.surface,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(children: [
              const Icon(Icons.calendar_month_outlined,
                  color: AppColors.primary),
              const SizedBox(width: 11),
              Expanded(
                child: Text(formatMonthYear(month.month),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              Text(formatMoney(month.total),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
      );
}
