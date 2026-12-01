import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'common.dart';

enum AppointmentMenuAction { edit, waiting, completed, cancelled, delete }

class AppointmentTile extends StatelessWidget {
  const AppointmentTile({
    super.key,
    required this.details,
    required this.onAction,
  });

  final AppointmentDetails details;
  final ValueChanged<AppointmentMenuAction> onAction;

  Color get _statusColor => switch (details.appointment.status) {
        AppointmentStatus.scheduled => AppColors.info,
        AppointmentStatus.waiting => AppColors.warning,
        AppointmentStatus.completed => AppColors.success,
        AppointmentStatus.cancelled => AppColors.danger,
      };

  @override
  Widget build(BuildContext context) {
    final color = Color(details.patientColorValue);
    final status = details.appointment.status;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md + 2, vertical: AppSpacing.md),
          child: Row(children: [
            Container(
              width: 4,
              height: 48,
              decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(width: AppSpacing.md),
            CircleAvatar(
              backgroundColor: color.withValues(alpha: .13),
              foregroundColor: color,
              child: Text(details.patientName.substring(0, 1),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(details.patientName,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(details.treatmentName,
                      style: Theme.of(context).textTheme.bodySmall),
                  if (status != AppointmentStatus.scheduled) ...[
                    const SizedBox(height: 4),
                    StatusPill(label: status.label, color: _statusColor),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatTime(details.appointment.startAt),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 12)),
                PopupMenuButton<AppointmentMenuAction>(
                  tooltip: 'خيارات الموعد',
                  padding: EdgeInsets.zero,
                  onSelected: onAction,
                  itemBuilder: (context) => [
                    _item(AppointmentMenuAction.edit, Icons.edit_outlined,
                        'تعديل'),
                    if (status != AppointmentStatus.waiting)
                      _item(AppointmentMenuAction.waiting,
                          Icons.hourglass_top_rounded, 'وصل المريض'),
                    if (status != AppointmentStatus.completed)
                      _item(AppointmentMenuAction.completed,
                          Icons.check_circle_outline_rounded, 'تم الكشف'),
                    if (status != AppointmentStatus.cancelled)
                      _item(AppointmentMenuAction.cancelled,
                          Icons.event_busy_outlined, 'إلغاء الموعد'),
                    _item(AppointmentMenuAction.delete,
                        Icons.delete_outline_rounded, 'حذف',
                        color: AppColors.danger),
                  ],
                ),
              ],
            ),
          ]),
        ),
      ),
    );
  }

  PopupMenuItem<AppointmentMenuAction> _item(
          AppointmentMenuAction value, IconData icon, String label,
          {Color? color}) =>
      PopupMenuItem(
        value: value,
        child: Row(children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: AppSpacing.sm),
          Text(label, style: TextStyle(color: color)),
        ]),
      );
}

class PatientTile extends StatelessWidget {
  const PatientTile(
      {super.key, required this.item, required this.detail, this.onTap});

  final PatientListItem item;
  final String detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final patient = item.patient;
    final color = Color(patient.colorValue);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: color.withValues(alpha: .15),
                foregroundColor: color,
                child: Text(patient.initials,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(patient.name,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('$detail • ${patient.phone ?? 'لا يوجد رقم هاتف'}',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded, color: AppColors.muted),
            ]),
          ),
        ),
      ),
    );
  }
}

class PaymentTile extends StatelessWidget {
  const PaymentTile({
    super.key,
    required this.details,
    required this.onEdit,
    required this.onDelete,
  });

  final PaymentDetails details;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final payment = details.payment;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(children: [
            const CircleAvatar(
              radius: 19,
              backgroundColor: AppColors.tint,
              foregroundColor: AppColors.primary,
              child: Icon(Icons.payments_outlined, size: 20),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(details.patientName,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(payment.isFullPayment ? 'سداد كامل' : 'دفعة جزئية',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Text(formatMoney(payment.amount),
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.primary)),
            PopupMenuButton<String>(
              tooltip: 'خيارات الدفعة',
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(children: [
                    Icon(Icons.edit_outlined, size: 20),
                    SizedBox(width: AppSpacing.sm),
                    Text('تعديل'),
                  ]),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(children: [
                    Icon(Icons.delete_outline_rounded,
                        size: 20, color: AppColors.danger),
                    SizedBox(width: AppSpacing.sm),
                    Text('حذف', style: TextStyle(color: AppColors.danger)),
                  ]),
                ),
              ],
            ),
          ]),
        ),
      ),
    );
  }
}

/// Seven-day strip. Tapping a day selects it; the calendar button jumps to
/// any date and re-centres the strip.
class DateStrip extends StatelessWidget {
  const DateStrip({
    super.key,
    required this.center,
    required this.selected,
    required this.today,
    required this.onSelected,
    required this.onPickDate,
  });

  final DateTime center;
  final DateTime selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelected;
  final VoidCallback onPickDate;

  static ValueKey<String> keyFor(DateTime d) =>
      ValueKey('day-${d.year}-${d.month}-${d.day}');

  @override
  Widget build(BuildContext context) {
    final days = List.generate(
        7, (i) => DateTime(center.year, center.month, center.day + i - 3));
    return Row(children: [
      for (final day in days)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: _DayCell(
              key: keyFor(day),
              day: day,
              selected: isSameDay(day, selected),
              isToday: isSameDay(day, today),
              onTap: () => onSelected(day),
            ),
          ),
        ),
      IconButton(
        tooltip: 'اختيار تاريخ',
        onPressed: onPickDate,
        icon: const Icon(Icons.edit_calendar_outlined),
        color: AppColors.primary,
      ),
    ]);
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.day,
    required this.selected,
    required this.isToday,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: selected ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 66,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? AppColors.primary
                    : (isToday ? AppColors.accent : AppColors.line),
                width: isToday && !selected ? 1.6 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(arabicWeekdayLetter(day.weekday),
                    style: TextStyle(
                        fontSize: 12,
                        color: selected ? Colors.white70 : AppColors.muted)),
                const SizedBox(height: 4),
                Text(arabicDigits(day.day),
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: selected ? Colors.white : AppColors.ink)),
              ],
            ),
          ),
        ),
      );
}
