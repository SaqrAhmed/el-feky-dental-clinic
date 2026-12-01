import 'package:flutter/material.dart';

import '../data/clinic_scope.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/async_body.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';
import 'appointments_page.dart';
import 'dashboard_page.dart';
import 'patients_page.dart';
import 'profile_page.dart';
import 'reports_page.dart';

class ClinicShell extends StatefulWidget {
  const ClinicShell({super.key});

  @override
  State<ClinicShell> createState() => _ClinicShellState();
}

class _ClinicShellState extends State<ClinicShell> {
  int _index = 0;
  ValueNotifier<DateTime>? _selectedDay;

  static const _titles = [
    'نظرة عامة',
    'المرضى',
    'المواعيد',
    'التقارير والمالية'
  ];

  ValueNotifier<DateTime> get selectedDay =>
      _selectedDay ??= ValueNotifier(dayStart(ClinicScope.of(context).now()));

  @override
  void dispose() {
    _selectedDay?.dispose();
    super.dispose();
  }

  void _openProfile() => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const ProfilePage()));

  @override
  Widget build(BuildContext context) {
    final services = ClinicScope.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.xl,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_titles[_index],
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(ProfilePage.clinicName,
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'التنبيهات',
            onPressed: () => _showNotifications(context),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
            child: IconButton(
              tooltip: 'الملف الشخصي',
              onPressed: _openProfile,
              icon: const Icon(Icons.account_circle_outlined),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: IndexedStack(index: _index, children: [
              DashboardPage(
                  onShowAllAppointments: () => setState(() => _index = 2)),
              const PatientsPage(),
              AppointmentsPage(selectedDay: selectedDay),
              const ReportsPage(),
            ]),
          ),
        ),
      ),
      floatingActionButton: _index == 0 || _index == 2
          ? FloatingActionButton.extended(
              onPressed: () => showAppointmentSheet(
                context,
                initialDay:
                    _index == 2 ? selectedDay.value : dayStart(services.now()),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('موعد جديد'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.grid_view_rounded), label: 'الرئيسية'),
          NavigationDestination(
              icon: Icon(Icons.people_outline_rounded),
              selectedIcon: Icon(Icons.people_rounded),
              label: 'المرضى'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'المواعيد'),
          NavigationDestination(
              icon: Icon(Icons.analytics_outlined),
              selectedIcon: Icon(Icons.analytics_rounded),
              label: 'التقارير'),
        ],
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('التنبيهات', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child:
                    AsyncBody<(List<AppointmentDetails>, List<PaymentDetails>)>(
                  load: (s) async => (
                    await s.appointments.forDay(s.now()),
                    await s.payments.forDay(s.now()),
                  ),
                  builder: (context, data) {
                    final upcoming = data.$1.where((a) =>
                        a.appointment.status == AppointmentStatus.scheduled ||
                        a.appointment.status == AppointmentStatus.waiting);
                    final tiles = <Widget>[
                      for (final a in upcoming)
                        _NotificationTile(
                          icon: Icons.calendar_month_rounded,
                          title: 'موعد ${a.patientName}',
                          subtitle:
                              'اليوم، ${formatTime(a.appointment.startAt)}',
                          color: AppColors.primary,
                        ),
                      for (final p in data.$2)
                        _NotificationTile(
                          icon: Icons.payments_outlined,
                          title: 'دفعة مسجلة',
                          subtitle:
                              '${p.patientName} • ${formatMoney(p.payment.amount)}',
                          color: AppColors.success,
                        ),
                    ];
                    if (tiles.isEmpty) {
                      return const EmptyState(
                        icon: Icons.notifications_off_outlined,
                        title: 'لا توجد تنبيهات اليوم',
                      );
                    }
                    return ListView(shrinkWrap: true, children: tiles);
                  },
                ),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: const Text('تمت القراءة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: .12),
                foregroundColor: color,
                child: Icon(icon),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ]),
          ),
        ),
      );
}
