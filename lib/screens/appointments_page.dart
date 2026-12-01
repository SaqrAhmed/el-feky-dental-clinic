import 'package:flutter/material.dart';

import '../data/clinic_scope.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/appointment_actions.dart';
import '../widgets/async_body.dart';
import '../widgets/common.dart';
import '../widgets/tiles.dart';

/// Day schedule. [selectedDay] is shared with the shell so the "new
/// appointment" button starts on the day being viewed.
class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({super.key, required this.selectedDay});

  final ValueNotifier<DateTime> selectedDay;

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  late DateTime _center = widget.selectedDay.value;

  @override
  void initState() {
    super.initState();
    widget.selectedDay.addListener(_onSelectedChanged);
  }

  @override
  void dispose() {
    widget.selectedDay.removeListener(_onSelectedChanged);
    super.dispose();
  }

  void _onSelectedChanged() => setState(() {});

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.selectedDay.value,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    _center = picked;
    widget.selectedDay.value = dayStart(picked);
  }

  @override
  Widget build(BuildContext context) {
    final services = ClinicScope.of(context);
    final selected = widget.selectedDay.value;
    final theme = Theme.of(context);
    return AsyncBody<List<AppointmentDetails>>(
      reloadKey: selected,
      load: (s) => s.appointments.forDay(selected),
      builder: (context, appointments) {
        final active = appointments
            .where((a) => a.appointment.status != AppointmentStatus.cancelled)
            .length;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            DateStrip(
              center: _center,
              selected: selected,
              today: services.now(),
              onSelected: (day) => widget.selectedDay.value = dayStart(day),
              onPickDate: _pickDate,
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionTitle('مواعيد ${formatDayLabel(selected)}',
                trailing: Text(appointmentCountPhrase(active),
                    style: theme.textTheme.bodySmall)),
            const SizedBox(height: AppSpacing.md),
            if (appointments.isEmpty)
              const EmptyState(
                icon: Icons.event_available_outlined,
                title: 'لا توجد مواعيد في هذا اليوم',
                subtitle: 'اضغط "موعد جديد" لإضافة موعد',
              )
            else
              for (final a in appointments)
                AppointmentTile(
                  details: a,
                  onAction: (action) =>
                      handleAppointmentAction(context, a, action),
                ),
          ],
        );
      },
    );
  }
}
