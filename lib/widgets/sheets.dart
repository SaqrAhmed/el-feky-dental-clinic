import 'package:flutter/material.dart';

import '../data/clinic_scope.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'common.dart';

EdgeInsets _sheetPadding(BuildContext context) => EdgeInsets.fromLTRB(
    24, 8, 24, MediaQuery.viewInsetsOf(context).bottom + 28);

/// Opens the add/edit appointment sheet. Shows a message if there are no
/// patients yet. Reports the outcome with a snackbar.
Future<void> showAppointmentSheet(
  BuildContext context, {
  AppointmentDetails? existing,
  required DateTime initialDay,
  int? initialPatientId,
}) async {
  final services = ClinicScope.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final patients = await services.patients.getAll();
  final treatments = await services.treatments.getAll();
  if (!context.mounted) return;
  if (patients.isEmpty) {
    showSnack(messenger, 'أضف مريضًا أولًا من صفحة المرضى');
    return;
  }
  final message = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (_) => AppointmentSheet(
      patients: patients,
      treatments: treatments,
      existing: existing,
      initialDay: initialDay,
      initialPatientId: initialPatientId,
    ),
  );
  if (message != null) showSnack(messenger, message);
}

class AppointmentSheet extends StatefulWidget {
  const AppointmentSheet({
    super.key,
    required this.patients,
    required this.treatments,
    required this.initialDay,
    this.existing,
    this.initialPatientId,
  });

  final List<Patient> patients;
  final List<Treatment> treatments;
  final AppointmentDetails? existing;
  final DateTime initialDay;
  final int? initialPatientId;

  @override
  State<AppointmentSheet> createState() => _AppointmentSheetState();
}

class _AppointmentSheetState extends State<AppointmentSheet> {
  int? _patientId;
  late int _treatmentId;
  late DateTime _day;
  TimeOfDay? _time;
  String? _error;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing?.appointment;
    _patientId = existing?.patientId ?? widget.initialPatientId;
    _treatmentId = existing?.treatmentId ?? widget.treatments.first.id!;
    _day = dayStart(existing?.startAt ?? widget.initialDay);
    if (existing != null) _time = TimeOfDay.fromDateTime(existing.startAt);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    if (_patientId == null) {
      setState(() => _error = 'اختر المريض أولًا');
      return;
    }
    final time = _time;
    if (time == null) {
      setState(() => _error = 'حدد وقت الموعد');
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    final services = ClinicScope.of(context);
    final startAt =
        DateTime(_day.year, _day.month, _day.day, time.hour, time.minute);
    final patientName =
        widget.patients.firstWhere((p) => p.id == _patientId).name;
    final existing = widget.existing?.appointment;
    await services.run(() => existing == null
        ? services.appointments.insert(Appointment(
            patientId: _patientId!,
            treatmentId: _treatmentId,
            startAt: startAt,
          ))
        : services.appointments.update(existing.copyWith(
            patientId: _patientId,
            treatmentId: _treatmentId,
            startAt: startAt,
          )));
    if (!mounted) return;
    Navigator.pop(context,
        _isEdit ? 'تم تعديل الموعد بنجاح' : 'تم حفظ موعد $patientName بنجاح');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: _sheetPadding(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_isEdit ? 'تعديل الموعد' : 'إضافة موعد جديد',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            DropdownButtonFormField<int>(
              initialValue: _patientId,
              hint: const Text('اختر المريض'),
              decoration: const InputDecoration(
                labelText: 'اسم المريض',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              items: [
                for (final p in widget.patients)
                  DropdownMenuItem(value: p.id, child: Text(p.name)),
              ],
              onChanged: (value) => setState(() => _patientId = value),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_rounded),
              label: Text('التاريخ: ${formatFullDate(_day)}'),
              style: _pickerButtonStyle,
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: _pickTime,
              icon: const Icon(Icons.access_time_rounded),
              label: Text(_time == null
                  ? 'اختر وقت الموعد'
                  : 'الوقت: ${formatTime(DateTime(2000, 1, 1, _time!.hour, _time!.minute))}'),
              style: _pickerButtonStyle,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<int>(
              initialValue: _treatmentId,
              decoration: const InputDecoration(
                labelText: 'نوع الزيارة',
                prefixIcon: Icon(Icons.medical_services_outlined),
              ),
              items: [
                for (final t in widget.treatments)
                  DropdownMenuItem(value: t.id, child: Text(t.name)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _treatmentId = value);
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(_error!, style: const TextStyle(color: AppColors.danger)),
            ],
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_isEdit ? 'حفظ التعديل' : 'حفظ الموعد'),
            ),
          ],
        ),
      ),
    );
  }

  static final _pickerButtonStyle = OutlinedButton.styleFrom(
    foregroundColor: AppColors.ink,
    side: const BorderSide(color: AppColors.line),
    alignment: AlignmentDirectional.centerStart,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
  );
}

/// Opens the add/edit payment sheet.
Future<void> showPaymentSheet(BuildContext context,
    {PaymentDetails? existing}) async {
  final services = ClinicScope.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final patients = await services.patients.getAll();
  if (!context.mounted) return;
  final message = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (_) => PaymentSheet(patients: patients, existing: existing),
  );
  if (message != null) showSnack(messenger, message);
}

class PaymentSheet extends StatefulWidget {
  const PaymentSheet({super.key, required this.patients, this.existing});

  final List<Patient> patients;
  final PaymentDetails? existing;

  @override
  State<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<PaymentSheet> {
  late final TextEditingController _patient;
  late final TextEditingController _amount;
  late bool _isFull;
  int? _selectedId;
  String? _patientError;
  String? _amountError;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _patient = TextEditingController(text: existing?.patientName ?? '');
    _amount = TextEditingController(
        text: existing == null ? '' : '${existing.payment.amount}');
    _isFull = existing?.payment.isFullPayment ?? false;
    _selectedId = existing?.payment.patientId;
  }

  @override
  void dispose() {
    _patient.dispose();
    _amount.dispose();
    super.dispose();
  }

  Patient? _resolvePatient() {
    final name = _patient.text.trim();
    if (name.isEmpty) return null;
    for (final p in widget.patients) {
      if (p.id == _selectedId && p.name == name) return p;
    }
    for (final p in widget.patients) {
      if (p.name == name) return p;
    }
    return null;
  }

  Future<void> _save() async {
    final patient = _resolvePatient();
    final amount = int.tryParse(latinDigits(_amount.text.trim()));
    setState(() {
      _patientError = patient == null ? 'اختر مريضًا مسجلًا من القائمة' : null;
      _amountError =
          (amount == null || amount <= 0) ? 'أدخل مبلغًا صحيحًا' : null;
    });
    if (patient == null || amount == null || amount <= 0) return;
    setState(() => _saving = true);
    final services = ClinicScope.of(context);
    final existing = widget.existing?.payment;
    await services.run(() => existing == null
        ? services.payments.insert(Payment(
            patientId: patient.id!,
            amount: amount,
            isFullPayment: _isFull,
            paidAt: services.now(),
          ))
        : services.payments.update(existing.copyWith(
            patientId: patient.id,
            amount: amount,
            isFullPayment: _isFull,
          )));
    if (!mounted) return;
    Navigator.pop(
        context,
        _isEdit
            ? 'تم تعديل الدفعة بنجاح'
            : 'تم تسجيل دفعة ${patient.name} بقيمة $amount ج.م');
  }

  @override
  Widget build(BuildContext context) {
    final names = widget.patients.map((p) => p.name).toList();
    return SafeArea(
      child: SingleChildScrollView(
        padding: _sheetPadding(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_isEdit ? 'تعديل الدفعة' : 'تسجيل دفعة',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text('يمكن تسجيل دفعة من عدة جلسات أو سداد كامل.',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppSpacing.lg + 2),
            Autocomplete<String>(
              initialValue: TextEditingValue(text: _patient.text),
              optionsBuilder: (value) {
                final q = value.text.trim();
                return q.isEmpty ? names : names.where((n) => n.contains(q));
              },
              onSelected: (value) {
                _patient.text = value;
                _selectedId =
                    widget.patients.firstWhere((p) => p.name == value).id;
              },
              fieldViewBuilder: (context, controller, focusNode, _) {
                controller.addListener(() => _patient.text = controller.text);
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: InputDecoration(
                    labelText: 'اسم المريض',
                    hintText: 'اكتب جزءًا من الاسم',
                    errorText: _patientError,
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'المبلغ المدفوع',
                suffixText: 'ج.م',
                errorText: _amountError,
                prefixIcon: const Icon(Icons.payments_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.lg + 2),
            const Text('نوع الدفع',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.sm),
            Row(children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('دفعة جزئية')),
                  selected: !_isFull,
                  onSelected: (_) => setState(() => _isFull = false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('سداد كامل')),
                  selected: _isFull,
                  onSelected: (_) => setState(() => _isFull = true),
                ),
              ),
            ]),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(_isEdit ? 'حفظ التعديل' : 'حفظ الدفعة'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Add or edit dialog for a patient. Pops with the new/updated [Patient]
/// (not yet saved) or null.
class PatientDialog extends StatefulWidget {
  const PatientDialog({super.key, this.patient, required this.now});

  final Patient? patient;
  final DateTime now;

  @override
  State<PatientDialog> createState() => _PatientDialogState();
}

class _PatientDialogState extends State<PatientDialog> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.patient?.name);
    _phone = TextEditingController(text: widget.patient?.phone);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.isEmpty) {
      setState(() => _nameError = 'أدخل اسم المريض');
      return;
    }
    final phone = _phone.text.trim();
    final existing = widget.patient;
    Navigator.pop(
      context,
      existing != null
          ? existing.copyWith(
              name: name,
              phone: phone.isEmpty ? null : phone,
              clearPhone: phone.isEmpty)
          : Patient(
              name: name,
              phone: phone.isEmpty ? null : phone,
              colorValue: AppColors.patientPalette[
                      name.hashCode.abs() % AppColors.patientPalette.length]
                  .toARGB32(),
              createdAt: widget.now,
            ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(
            widget.patient == null ? 'إضافة مريض جديد' : 'تعديل بيانات المريض'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(
                  labelText: 'اسم المريض', errorText: _nameError),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'رقم الهاتف'),
            ),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء')),
          FilledButton(onPressed: _submit, child: const Text('حفظ')),
        ],
      );
}
