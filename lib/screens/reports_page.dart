import 'package:flutter/material.dart';

import '../data/clinic_scope.dart';
import '../data/clinic_services.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/async_body.dart';
import '../widgets/common.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AsyncBody<ClinicSummary>(
      load: (s) => s.loadSummary(),
      builder: (context, summary) {
        final now = ClinicScope.of(context).now();
        final maxTotal = summary.monthly
            .fold<int>(0, (max, m) => m.total > max ? m.total : max);
        return ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.page, AppSpacing.md, AppSpacing.page, 32),
          children: [
            GradientCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('تحصيلات ${arabicMonth(now.month)}',
                      style: const TextStyle(
                          color: AppColors.onDarkMuted,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: AppSpacing.sm),
                  Text(formatMoney(summary.monthTotal),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SectionTitle('مقارنة التحصيلات'),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: maxTotal == 0
                    ? const EmptyState(
                        icon: Icons.bar_chart_rounded,
                        title: 'لا توجد تحصيلات مسجلة بعد',
                        subtitle: 'ستظهر المقارنة بعد تسجيل أول دفعة',
                      )
                    : Column(children: [
                        for (final m in summary.monthly)
                          _MonthBar(month: m, maxTotal: maxTotal),
                      ]),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SectionTitle('ملخص العمل'),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(
                child: _SummaryCard(
                    title: 'مواعيد اليوم',
                    value: summary.todayCount,
                    icon: Icons.calendar_today_rounded,
                    color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _SummaryCard(
                    title: 'زيارات مكتملة',
                    value: summary.completed,
                    icon: Icons.check_circle_outline_rounded,
                    color: AppColors.success),
              ),
            ]),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(
                child: _SummaryCard(
                    title: 'حالات جديدة',
                    value: summary.newPatientsThisMonth,
                    icon: Icons.person_add_alt_1_rounded,
                    color: AppColors.info),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _SummaryCard(
                    title: 'حالات تنتظر',
                    value: summary.waiting,
                    icon: Icons.hourglass_top_rounded,
                    color: AppColors.warning),
              ),
            ]),
          ],
        );
      },
    );
  }
}

class _MonthBar extends StatelessWidget {
  const _MonthBar({required this.month, required this.maxTotal});

  final MonthTotal month;
  final int maxTotal;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(arabicMonth(month.month.month)),
                Text(formatMoney(month.total),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: month.total / maxTotal,
                minHeight: 8,
                backgroundColor: AppColors.tint,
                valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              ),
            ),
          ],
        ),
      );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 100,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, color: color, size: 21),
                    Text(arabicDigits(value),
                        style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
                const Spacer(),
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ),
      );
}
