import 'package:flutter/material.dart';

import '../data/clinic_scope.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/async_body.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';
import '../widgets/tiles.dart';

class _PatientsData {
  const _PatientsData(this.items, this.total);

  final List<PatientListItem> items;
  final int total;
}

class PatientsPage extends StatefulWidget {
  const PatientsPage({super.key});

  @override
  State<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends State<PatientsPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AsyncBody<_PatientsData>(
      reloadKey: _query,
      load: (s) async => _PatientsData(
          await s.patients.search(query: _query), await s.patients.count()),
      builder: (context, data) => ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.md, AppSpacing.page, 32),
        children: [
          Card(
            color: AppColors.tint,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(children: [
                const CircleAvatar(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  child: Icon(Icons.groups_rounded),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${arabicDigits(data.total)} مرضى مسجلين',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      Text('ابحث بالاسم أو رقم الهاتف',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: const InputDecoration(
              hintText: 'ابحث عن مريض...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => _addPatient(context),
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: const Text('إضافة مريض جديد'),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            _query.isEmpty
                ? 'آخر المرضى'
                : 'نتائج البحث (${arabicDigits(data.items.length)})',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (data.items.isEmpty)
            _query.isEmpty
                ? const EmptyState(
                    icon: Icons.people_outline_rounded,
                    title: 'لا يوجد مرضى بعد',
                    subtitle: 'اضغط "إضافة مريض جديد" للبدء',
                  )
                : const EmptyState(
                    icon: Icons.person_search_outlined,
                    title: 'لا يوجد مريض بهذه البيانات',
                  )
          else
            for (final item in data.items)
              PatientTile(
                item: item,
                detail: _detail(item, ClinicScope.of(context).now()),
                onTap: () => _showDetails(context, item),
              ),
        ],
      ),
    );
  }

  static String _detail(PatientListItem item, DateTime now) {
    final last = item.lastVisit;
    if (last != null) {
      return 'آخر زيارة: ${isSameDay(last, now) ? 'اليوم' : formatDayMonth(last)}';
    }
    return isSameDay(item.patient.createdAt, now)
        ? 'أضيف الآن'
        : 'لا توجد زيارات';
  }

  Future<void> _addPatient(BuildContext context) async {
    final services = ClinicScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final patient = await showDialog<Patient>(
      context: context,
      builder: (_) => PatientDialog(now: services.now()),
    );
    if (patient == null) return;
    await services.run(() => services.patients.insert(patient));
    showSnack(messenger, 'تمت إضافة المريض بنجاح');
  }

  Future<void> _editPatient(BuildContext context, Patient patient) async {
    final services = ClinicScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final edited = await showDialog<Patient>(
      context: context,
      builder: (_) => PatientDialog(patient: patient, now: services.now()),
    );
    if (edited == null) return;
    await services.run(() => services.patients.update(edited));
    showSnack(messenger, 'تم تعديل بيانات المريض');
  }

  Future<void> _deletePatient(BuildContext context, Patient patient) async {
    final services = ClinicScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirmDialog(
      context,
      title: 'حذف المريض',
      message: 'هل تريد حذف ${patient.name}؟ سيتم حذف مواعيده ودفعاته أيضًا.',
    );
    if (!ok) return;
    await services.run(() => services.patients.delete(patient.id!));
    showSnack(messenger, 'تم حذف المريض');
  }

  void _showDetails(BuildContext context, PatientListItem item) {
    final patient = item.patient;
    final now = ClinicScope.of(context).now();
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(patient.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(patient.phone ?? 'لا يوجد رقم هاتف',
                  style: const TextStyle(color: AppColors.muted)),
              const Divider(height: 28),
              Text(_detail(item, now),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSpacing.lg + 2),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _editPatient(context, patient);
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('تعديل'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _deletePatient(context, patient);
                    },
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('حذف'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.dangerSoft),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  showAppointmentSheet(
                    context,
                    initialDay: dayStart(now),
                    initialPatientId: patient.id,
                  );
                },
                icon: const Icon(Icons.event_available_outlined),
                label: const Text('حجز موعد لهذا المريض'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
