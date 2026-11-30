import 'package:flutter/material.dart';

void main() {
  runApp(const ElFekyClinicApp());
}

class AppColors {
  static const navy = Color(0xFF123B52);
  static const teal = Color(0xFF159A9C);
  static const mint = Color(0xFFE8F6F4);
  static const background = Color(0xFFF7FAFA);
  static const ink = Color(0xFF173042);
  static const muted = Color(0xFF6B7C86);
  static const line = Color(0xFFE4ECEC);
}

String _arabicDigits(Object value) => value
    .toString()
    .replaceAll('0', '٠')
    .replaceAll('1', '١')
    .replaceAll('2', '٢')
    .replaceAll('3', '٣')
    .replaceAll('4', '٤')
    .replaceAll('5', '٥')
    .replaceAll('6', '٦')
    .replaceAll('7', '٧')
    .replaceAll('8', '٨')
    .replaceAll('9', '٩');

String _arabicMonth(int month) {
  const months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  return months[month - 1];
}

class ClinicAppointment {
  final String time;
  final String patientName;
  final String treatment;
  final Color color;

  const ClinicAppointment({
    required this.time,
    required this.patientName,
    required this.treatment,
    required this.color,
  });

  ClinicAppointment copyWith({
    String? time,
    String? patientName,
    String? treatment,
    Color? color,
  }) {
    return ClinicAppointment(
      time: time ?? this.time,
      patientName: patientName ?? this.patientName,
      treatment: treatment ?? this.treatment,
      color: color ?? this.color,
    );
  }
}

class ElFekyClinicApp extends StatelessWidget {
  const ElFekyClinicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'عيادة الفقى',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        splashFactory: InkSparkle.splashFactory,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.teal,
          primary: AppColors.teal,
          surface: Colors.white,
        ),
        textTheme: ThemeData.light().textTheme.apply(
              bodyColor: AppColors.ink,
              displayColor: AppColors.ink,
              fontFamily: 'Arial',
            ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.ink,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.teal, width: 1.5),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          height: 72,
          elevation: 8,
          backgroundColor: Colors.white,
          indicatorColor: AppColors.mint,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? AppColors.teal : AppColors.muted,
            );
          }),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.ink,
          contentTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.line,
          thickness: 1,
        ),
        fontFamily: 'Arial',
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: ClinicShell(),
      ),
    );
  }
}

class ClinicShell extends StatefulWidget {
  const ClinicShell({super.key});

  @override
  State<ClinicShell> createState() => _ClinicShellState();
}

class _ClinicShellState extends State<ClinicShell> {
  int _selectedIndex = 0;
  final List<_PatientRecord> _patients = [
    const _PatientRecord('أم', 'أحمد محمود', '٠١٠١٢٣٤٥٦٧٨', 'آخر زيارة: اليوم',
        Color(0xFF5D82D1)),
    const _PatientRecord('سع', 'سارة علي', '٠١١٢٣٤٥٦٧٨٩',
        'آخر زيارة: ١٨ نوفمبر', AppColors.teal),
    const _PatientRecord('مس', 'محمود سمير', '٠١٢٣٤٥٦٧٨٩٠',
        'آخر زيارة: ١٧ نوفمبر', Color(0xFFE89F3C)),
    const _PatientRecord('نه', 'نهى أشرف', '٠١٥٢٣٤٥٦٧٨٩',
        'آخر زيارة: ١٦ نوفمبر', Color(0xFFA46DCA)),
  ];
  final List<ClinicAppointment> _appointments = [
    const ClinicAppointment(
        time: '٠٩:٣٠ ص',
        patientName: 'أحمد محمود',
        treatment: 'كشف ومتابعة',
        color: Color(0xFF5D82D1)),
    const ClinicAppointment(
        time: '١٠:٣٠ ص',
        patientName: 'سارة علي',
        treatment: 'تنظيف أسنان',
        color: AppColors.teal),
    const ClinicAppointment(
        time: '١٢:٠٠ م',
        patientName: 'محمود سمير',
        treatment: 'حشو عصب',
        color: Color(0xFFE89F3C)),
    const ClinicAppointment(
        time: '٠٢:٣٠ م',
        patientName: 'نهى أشرف',
        treatment: 'استشارة تقويم',
        color: Color(0xFFA46DCA)),
  ];
  final _titles = const [
    'نظرة عامة',
    'المرضى',
    'المواعيد',
    'التقارير والمالية'
  ];

  List<Widget> get _pages => [
        DashboardPage(
          appointments: _appointments,
          patientNames: _patients.map((patient) => patient.name).toList(),
          onEditAppointment: _editAppointment,
          onDeleteAppointment: _deleteAppointment,
          onShowAllAppointments: () => setState(() => _selectedIndex = 2),
        ),
        _PatientsPage(
          patients: _patients,
          onAddPatient: _addPatient,
          onEditPatient: _editPatient,
          onDeletePatient: _deletePatient,
        ),
        AppointmentsPage(
          appointments: _appointments,
          onEditAppointment: _editAppointment,
          onDeleteAppointment: _deleteAppointment,
        ),
        ReportsPage(appointments: _appointments),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_titles[_selectedIndex],
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            const Text('عيادة الفقى للأسنان',
                style: TextStyle(fontSize: 12, color: AppColors.muted)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Badge(
              smallSize: 8,
              backgroundColor: const Color(0xFFEE6C4D),
              child: IconButton(
                tooltip: 'التنبيهات',
                onPressed: _showNotifications,
                icon: const Icon(Icons.notifications_none_rounded),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: IndexedStack(index: _selectedIndex, children: _pages),
          ),
        ),
      ),
      floatingActionButton: _selectedIndex == 0 || _selectedIndex == 2
          ? FloatingActionButton.extended(
              onPressed: _addAppointment,
              backgroundColor: AppColors.teal,
              foregroundColor: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('موعد جديد',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        height: 72,
        elevation: 8,
        shadowColor: const Color(0x1A173042),
        selectedIndex: _selectedIndex,
        onDestinationSelected: (value) =>
            setState(() => _selectedIndex = value),
        indicatorColor: AppColors.mint,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.grid_view_rounded),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'الرئيسية'),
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

  void _showMessage(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _showNotifications() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'التنبيهات',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              const _NotificationTile(
                icon: Icons.calendar_month_rounded,
                title: 'موعد سارة علي',
                subtitle: 'اليوم، ١٠:٣٠ ص',
                color: AppColors.teal,
              ),
              const _NotificationTile(
                icon: Icons.payments_outlined,
                title: 'دفعة جديدة مسجلة',
                subtitle: 'سارة علي • ١٠٠٠ ج.م',
                color: Color(0xFF529A6D),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () => Navigator.pop(sheetContext),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.teal,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('تمت القراءة'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addAppointment() async {
    String? selectedPatient;
    TimeOfDay? selectedTime;
    var selectedTreatment = 'كشف ومتابعة';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
                24, 8, 24, MediaQuery.viewInsetsOf(context).bottom + 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('إضافة موعد جديد',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text('سيظهر الموعد فورًا في جدول اليوم.',
                    style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  initialValue: selectedPatient,
                  hint: const Text('اختر المريض'),
                  decoration: const InputDecoration(
                    labelText: 'اسم المريض',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  items: const [
                    'أحمد محمود',
                    'سارة علي',
                    'محمود سمير',
                    'نهى أشرف',
                  ]
                      .map((patient) => DropdownMenuItem(
                            value: patient,
                            child: Text(patient),
                          ))
                      .toList(),
                  onChanged: (value) =>
                      setSheetState(() => selectedPatient = value),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: selectedTime ?? TimeOfDay.now(),
                    );
                    if (time != null) {
                      setSheetState(() => selectedTime = time);
                    }
                  },
                  icon: const Icon(Icons.access_time_rounded),
                  label: Text(
                    selectedTime == null
                        ? 'اختر وقت الموعد'
                        : 'الوقت: ${_formatTimeOfDay(selectedTime!)}',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    alignment: AlignmentDirectional.centerStart,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedTreatment,
                  decoration: const InputDecoration(
                      labelText: 'نوع الزيارة',
                      prefixIcon: Icon(Icons.medical_services_outlined)),
                  items: const [
                    'كشف ومتابعة',
                    'تنظيف أسنان',
                    'حشو عصب',
                    'استشارة تقويم',
                    'خلع أسنان'
                  ]
                      .map((treatment) => DropdownMenuItem(
                          value: treatment, child: Text(treatment)))
                      .toList(),
                  onChanged: (value) =>
                      setSheetState(() => selectedTreatment = value!),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: () {
                    final patient = selectedPatient?.trim();
                    if (patient == null || patient.isEmpty) return;
                    setState(() => _appointments.add(ClinicAppointment(
                          time: selectedTime == null
                              ? 'يحدد لاحقًا'
                              : _formatTimeOfDay(selectedTime!),
                          patientName: patient,
                          treatment: selectedTreatment,
                          color: AppColors.teal,
                        )));
                    Navigator.pop(sheetContext);
                    _showMessage('تم حفظ موعد $patient بنجاح');
                  },
                  style: FilledButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: const Text('حفظ الموعد'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _editAppointment(ClinicAppointment appointment) async {
    String selectedPatient = appointment.patientName;
    TimeOfDay? selectedTime;
    var selectedTreatment = appointment.treatment;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              24,
              8,
              24,
              MediaQuery.viewInsetsOf(sheetContext).bottom + 28,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'تعديل الموعد',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  initialValue: selectedPatient,
                  decoration: const InputDecoration(
                    labelText: 'اسم المريض',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  items: const [
                    'أحمد محمود',
                    'سارة علي',
                    'محمود سمير',
                    'نهى أشرف',
                  ]
                      .map((patient) => DropdownMenuItem(
                            value: patient,
                            child: Text(patient),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setSheetState(() => selectedPatient = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final time = await showTimePicker(
                      context: sheetContext,
                      initialTime: selectedTime ?? TimeOfDay.now(),
                    );
                    if (time != null) {
                      setSheetState(() => selectedTime = time);
                    }
                  },
                  icon: const Icon(Icons.access_time_rounded),
                  label: Text(selectedTime == null
                      ? 'الوقت الحالي: ${appointment.time}'
                      : 'الوقت: ${_formatTimeOfDay(selectedTime!)}'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    alignment: AlignmentDirectional.centerStart,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 16),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedTreatment,
                  decoration: const InputDecoration(
                    labelText: 'نوع الزيارة',
                    prefixIcon: Icon(Icons.medical_services_outlined),
                  ),
                  items: const [
                    'كشف ومتابعة',
                    'تنظيف أسنان',
                    'حشو عصب',
                    'استشارة تقويم',
                    'خلع أسنان',
                  ]
                      .map((treatment) => DropdownMenuItem(
                            value: treatment,
                            child: Text(treatment),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setSheetState(() => selectedTreatment = value);
                    }
                  },
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      final index = _appointments.indexOf(appointment);
                      if (index != -1) {
                        _appointments[index] = appointment.copyWith(
                          patientName: selectedPatient,
                          treatment: selectedTreatment,
                          time: selectedTime == null
                              ? appointment.time
                              : _formatTimeOfDay(selectedTime!),
                        );
                      }
                    });
                    Navigator.pop(sheetContext);
                    _showMessage('تم تعديل الموعد بنجاح');
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('حفظ التعديل'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _deleteAppointment(ClinicAppointment appointment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الموعد'),
        content: Text('هل تريد حذف موعد ${appointment.patientName}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFCA4B4B),
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() => _appointments.remove(appointment));
      _showMessage('تم حذف الموعد');
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute;
    final period = time.period == DayPeriod.am ? 'ص' : 'م';
    final minuteText = minute.toString().padLeft(2, '0');
    return '${_toArabicDigits(hour)}:${_toArabicDigits(minuteText)} $period';
  }

  String _toArabicDigits(Object value) => value
      .toString()
      .replaceAll('0', '٠')
      .replaceAll('1', '١')
      .replaceAll('2', '٢')
      .replaceAll('3', '٣')
      .replaceAll('4', '٤')
      .replaceAll('5', '٥')
      .replaceAll('6', '٦')
      .replaceAll('7', '٧')
      .replaceAll('8', '٨')
      .replaceAll('9', '٩');

  void _addPatient(_PatientRecord patient) {
    setState(() => _patients.insert(0, patient));
  }

  void _editPatient(_PatientRecord oldPatient, _PatientRecord editedPatient) {
    setState(() {
      final index = _patients.indexOf(oldPatient);
      if (index != -1) _patients[index] = editedPatient;
    });
  }

  void _deletePatient(_PatientRecord patient) {
    setState(() => _patients.remove(patient));
  }
}

class DashboardPage extends StatefulWidget {
  final List<ClinicAppointment> appointments;
  final List<String> patientNames;
  final ValueChanged<ClinicAppointment> onEditAppointment;
  final ValueChanged<ClinicAppointment> onDeleteAppointment;
  final VoidCallback onShowAllAppointments;
  const DashboardPage({
    super.key,
    required this.appointments,
    required this.patientNames,
    required this.onEditAppointment,
    required this.onDeleteAppointment,
    required this.onShowAllAppointments,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _todayTotal = 1850;
  int _monthTotal = 12400;
  final List<_PaymentRecord> _todayPayments = [
    const _PaymentRecord('أحمد محمود', 850, false),
    const _PaymentRecord('سارة علي', 1000, true),
  ];
  final List<_MonthCollection> _monthlyCollections = [
    const _MonthCollection('نوفمبر ٢٠٢٦', 12400, true),
    const _MonthCollection('أكتوبر ٢٠٢٦', 18300, false),
    const _MonthCollection('سبتمبر ٢٠٢٦', 15950, false),
  ];

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final weekday = const [
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ][today.weekday - 1];
    final dateLabel =
        '$weekday، ${_arabicDigits(today.day)} ${_arabicMonth(today.month)} ${_arabicDigits(today.year)}';
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 104),
      children: [
        const Text('صباح الخير، د. إسلام',
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.ink)),
        const SizedBox(height: 5),
        Text(dateLabel, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 22),
        _TodayCard(appointmentCount: widget.appointments.length),
        const SizedBox(height: 24),
        const Text('التحصيلات',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        _CollectionSummaryCard(
            todayTotal: _todayTotal, monthTotal: _monthTotal),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _showPaymentSheet(),
          icon: const Icon(Icons.payments_outlined),
          label: const Text('تسجيل دفعة مريض'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.teal,
            side: const BorderSide(color: AppColors.teal),
            padding: const EdgeInsets.symmetric(vertical: 13),
          ),
        ),
        const SizedBox(height: 24),
        const Text('ملخص اليوم',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              child: _MetricCard(
                  value: '${widget.appointments.length}',
                  label: 'مواعيد اليوم',
                  icon: Icons.calendar_today_rounded,
                  color: AppColors.teal)),
          SizedBox(width: 12),
          Expanded(
              child: _MetricCard(
                  value: '٣',
                  label: 'حالات جديدة',
                  icon: Icons.person_add_alt_1_rounded,
                  color: Color(0xFF5D82D1))),
        ]),
        const SizedBox(height: 12),
        const Row(children: [
          Expanded(
              child: _MetricCard(
                  value: '٢',
                  label: 'في الانتظار',
                  icon: Icons.hourglass_top_rounded,
                  color: Color(0xFFE89F3C))),
          SizedBox(width: 12),
          Expanded(
              child: _MetricCard(
                  value: '٥',
                  label: 'زيارات مكتملة',
                  icon: Icons.check_circle_outline_rounded,
                  color: Color(0xFF529A6D))),
        ]),
        const SizedBox(height: 26),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('دفعات اليوم',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text('${_todayPayments.length} عمليات',
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ]),
        const SizedBox(height: 8),
        ..._todayPayments.map(
          (payment) => _PaymentTile(
            payment: payment,
            onEdit: () => _showPaymentSheet(payment: payment),
            onDelete: () => _confirmDeletePayment(payment),
          ),
        ),
        const SizedBox(height: 18),
        const Text('سجل التحصيل الشهري',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        ..._monthlyCollections
            .map((collection) => _MonthCollectionTile(collection: collection)),
        const SizedBox(height: 26),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('مواعيد اليوم',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          TextButton(
            onPressed: widget.onShowAllAppointments,
            child: const Text('عرض الكل'),
          ),
        ]),
        ...widget.appointments.take(3).map((appointment) => _AppointmentTile(
              time: appointment.time,
              name: appointment.patientName,
              treatment: appointment.treatment,
              color: appointment.color,
              onEdit: () => widget.onEditAppointment(appointment),
              onDelete: () => widget.onDeleteAppointment(appointment),
            )),
      ],
    );
  }

  Future<void> _showPaymentSheet({_PaymentRecord? payment}) async {
    final amountController =
        TextEditingController(text: payment == null ? '' : '${payment.amount}');
    final patientController =
        TextEditingController(text: payment?.patient ?? '');
    var isFullPayment = payment?.isFullPayment ?? false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
                24, 8, 24, MediaQuery.viewInsetsOf(context).bottom + 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(payment == null ? 'تسجيل دفعة' : 'تعديل الدفعة',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text('يمكن تسجيل دفعة من عدة جلسات أو سداد كامل.',
                    style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 18),
                Autocomplete<String>(
                  initialValue: TextEditingValue(text: patientController.text),
                  optionsBuilder: (TextEditingValue value) {
                    if (value.text.trim().isEmpty) {
                      return widget.patientNames;
                    }
                    return widget.patientNames.where(
                      (name) => name.contains(value.text.trim()),
                    );
                  },
                  onSelected: (value) {
                    patientController.text = value;
                  },
                  fieldViewBuilder:
                      (context, controller, focusNode, onFieldSubmitted) {
                    controller.addListener(() {
                      patientController.text = controller.text;
                    });
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: const InputDecoration(
                        labelText: 'اسم المريض',
                        hintText: 'اكتب جزءًا من الاسم',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'المبلغ المدفوع',
                      suffixText: 'ج.م',
                      prefixIcon: Icon(Icons.payments_outlined)),
                ),
                const SizedBox(height: 18),
                const Text('نوع الدفع',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                      child: ChoiceChip(
                    label: const Center(child: Text('دفعة جزئية')),
                    selected: !isFullPayment,
                    onSelected: (_) =>
                        setSheetState(() => isFullPayment = false),
                  )),
                  const SizedBox(width: 10),
                  Expanded(
                      child: ChoiceChip(
                    label: const Center(child: Text('سداد كامل')),
                    selected: isFullPayment,
                    onSelected: (_) =>
                        setSheetState(() => isFullPayment = true),
                  )),
                ]),
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: () {
                    final amount = int.tryParse(amountController.text.trim());
                    final patient = patientController.text.trim();
                    if (patient.isEmpty || amount == null || amount <= 0) {
                      return;
                    }
                    setState(() {
                      if (payment == null) {
                        _todayTotal += amount;
                        _monthTotal += amount;
                        _todayPayments.insert(
                            0, _PaymentRecord(patient, amount, isFullPayment));
                      } else {
                        final index = _todayPayments.indexOf(payment);
                        if (index != -1) {
                          _todayPayments[index] =
                              _PaymentRecord(patient, amount, isFullPayment);
                          _todayTotal += amount - payment.amount;
                          _monthTotal += amount - payment.amount;
                        }
                      }
                      _monthlyCollections[0] =
                          _MonthCollection('نوفمبر ٢٠٢٦', _monthTotal, true);
                    });
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                          content: Text(payment == null
                              ? 'تم تسجيل دفعة $patient بقيمة $amount ج.م'
                              : 'تم تعديل الدفعة بنجاح')),
                    );
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: Text(payment == null ? 'حفظ الدفعة' : 'حفظ التعديل'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      patientController.dispose();
      amountController.dispose();
    });
  }

  Future<void> _confirmDeletePayment(_PaymentRecord payment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الدفعة'),
        content: Text(
          'هل تريد حذف دفعة ${payment.patient} بقيمة ${payment.amount} ج.م؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFCA4B4B),
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      if (!mounted) return;
      setState(() {
        _todayPayments.remove(payment);
        _todayTotal -= payment.amount;
        _monthTotal -= payment.amount;
        if (_todayTotal < 0) _todayTotal = 0;
        if (_monthTotal < 0) _monthTotal = 0;
        _monthlyCollections[0] =
            _MonthCollection('نوفمبر ٢٠٢٦', _monthTotal, true);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف الدفعة')),
      );
    }
  }
}

class _PaymentRecord {
  final String patient;
  final int amount;
  final bool isFullPayment;
  const _PaymentRecord(this.patient, this.amount, this.isFullPayment);
}

class _MonthCollection {
  final String month;
  final int amount;
  final bool isCurrent;
  const _MonthCollection(this.month, this.amount, this.isCurrent);
}

class _CollectionSummaryCard extends StatelessWidget {
  final int todayTotal;
  final int monthTotal;
  const _CollectionSummaryCard(
      {required this.todayTotal, required this.monthTotal});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF123B52), Color(0xFF1C5A70)],
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x24123B52),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(children: [
          Expanded(
              child: _MoneyTotal(label: 'تحصيلات اليوم', amount: todayTotal)),
          Container(width: 1, height: 52, color: Colors.white24),
          Expanded(
              child: _MoneyTotal(label: 'تحصيلات الشهر', amount: monthTotal)),
        ]),
      );
}

class _MoneyTotal extends StatelessWidget {
  final String label;
  final int amount;
  const _MoneyTotal({required this.label, required this.amount});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: Color(0xFFC7DDE3))),
          const SizedBox(height: 6),
          Text('$amount ج.م',
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
        ],
      );
}

class _PaymentTile extends StatelessWidget {
  final _PaymentRecord payment;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PaymentTile({
    required this.payment,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: AppColors.mint,
            foregroundColor: AppColors.teal,
            child: const Icon(Icons.payments_outlined, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(payment.patient,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(payment.isFullPayment ? 'سداد كامل' : 'دفعة جزئية',
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.muted)),
              ])),
          Text('${payment.amount} ج.م',
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: AppColors.teal)),
          PopupMenuButton<String>(
            tooltip: 'خيارات الدفعة',
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'edit',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.edit_outlined),
                  title: Text('تعديل'),
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.delete_outline_rounded,
                      color: Color(0xFFCA4B4B)),
                  title: Text('حذف'),
                ),
              ),
            ],
          ),
        ]),
      );
}

class _MonthCollectionTile extends StatelessWidget {
  final _MonthCollection collection;
  const _MonthCollectionTile({required this.collection});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: collection.isCurrent ? AppColors.mint : Colors.white,
          border: Border.all(
              color: collection.isCurrent
                  ? const Color(0xFFBFE3DE)
                  : AppColors.line),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(children: [
          const Icon(Icons.calendar_month_outlined, color: AppColors.teal),
          const SizedBox(width: 11),
          Expanded(
              child: Text(collection.month,
                  style: const TextStyle(fontWeight: FontWeight.w700))),
          Text('${collection.amount} ج.م',
              style: const TextStyle(fontWeight: FontWeight.w800)),
        ]),
      );
}

class _PatientsPage extends StatefulWidget {
  final List<_PatientRecord> patients;
  final ValueChanged<_PatientRecord> onAddPatient;
  final void Function(_PatientRecord, _PatientRecord) onEditPatient;
  final ValueChanged<_PatientRecord> onDeletePatient;

  const _PatientsPage({
    required this.patients,
    required this.onAddPatient,
    required this.onEditPatient,
    required this.onDeletePatient,
  });

  @override
  State<_PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends State<_PatientsPage> {
  String _query = '';

  List<_PatientRecord> get _visiblePatients {
    if (_query.isEmpty) return widget.patients;
    final normalizedQuery =
        _query.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
    return widget.patients.where((patient) {
      final normalizedName =
          patient.name.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
      final normalizedPhone = patient.phone.replaceAll(RegExp(r'\D'), '');
      final normalizedPhoneQuery =
          normalizedQuery.replaceAll(RegExp(r'\D'), '');
      return normalizedName.contains(normalizedQuery) ||
          (normalizedPhoneQuery.isNotEmpty &&
              normalizedPhone.contains(normalizedPhoneQuery));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visiblePatients = _visiblePatients;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: AppColors.mint, borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            const CircleAvatar(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.teal,
                child: Icon(Icons.groups_rounded)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('${widget.patients.length} مرضى مسجلين',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, color: AppColors.ink)),
                  const SizedBox(height: 3),
                  const Text('ابحث بالاسم أو رقم الهاتف',
                      style: TextStyle(fontSize: 12, color: AppColors.muted)),
                ])),
          ]),
        ),
        const SizedBox(height: 16),
        _SearchBox(onChanged: (value) => setState(() => _query = value.trim())),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _showAddPatientDialog,
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text('إضافة مريض جديد'),
          style: FilledButton.styleFrom(
              backgroundColor: AppColors.teal,
              padding: const EdgeInsets.symmetric(vertical: 14)),
        ),
        const SizedBox(height: 24),
        Text(
            _query.isEmpty
                ? 'آخر المرضى'
                : 'نتائج البحث (${visiblePatients.length})',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        if (visiblePatients.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 38),
            child: Column(children: [
              Icon(Icons.person_search_outlined,
                  size: 46, color: AppColors.muted),
              SizedBox(height: 10),
              Text('لا يوجد مريض بهذه البيانات',
                  style: TextStyle(color: AppColors.muted)),
            ]),
          )
        else
          ...visiblePatients.map((patient) => _PatientTile(
                initials: patient.initials,
                name: patient.name,
                detail: patient.detail,
                phone: patient.phone,
                color: patient.color,
                onTap: () => _showPatientDetails(patient),
              )),
      ],
    );
  }

  Future<void> _showAddPatientDialog() async {
    final patient = await showDialog<_PatientRecord>(
      context: context,
      builder: (dialogContext) => const _AddPatientDialog(),
    );
    if (patient == null || !mounted) return;
    widget.onAddPatient(patient);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('تمت إضافة المريض بنجاح')));
  }

  void _showPatientDetails(_PatientRecord patient) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
          child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(patient.name,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(patient.phone,
                  style: const TextStyle(color: AppColors.muted)),
              const Divider(height: 28),
              Text(patient.detail,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showEditPatientDialog(patient);
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('تعديل'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _confirmDeletePatient(patient);
                    },
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('حذف'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFCA4B4B),
                      side: const BorderSide(color: Color(0xFFF1D0D0)),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              FilledButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.description_outlined),
                  label: const Text('فتح ملف المريض')),
            ]),
      )),
    );
  }

  Future<void> _showEditPatientDialog(_PatientRecord patient) async {
    final editedPatient = await showDialog<_PatientRecord>(
      context: context,
      builder: (dialogContext) => _AddPatientDialog(patient: patient),
    );
    if (editedPatient == null || !mounted) return;
    widget.onEditPatient(patient, editedPatient);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تعديل بيانات المريض')),
    );
  }

  Future<void> _confirmDeletePatient(_PatientRecord patient) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف المريض'),
        content: Text('هل تريد حذف ${patient.name}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFCA4B4B),
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      if (!mounted) return;
      widget.onDeletePatient(patient);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف المريض')),
      );
    }
  }
}

class _AddPatientDialog extends StatefulWidget {
  final _PatientRecord? patient;
  const _AddPatientDialog({this.patient});

  @override
  State<_AddPatientDialog> createState() => _AddPatientDialogState();
}

class _AddPatientDialogState extends State<_AddPatientDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.patient?.name);
    _phoneController = TextEditingController(
      text: widget.patient?.phone == 'لا يوجد رقم هاتف'
          ? ''
          : widget.patient?.phone,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
          widget.patient == null ? 'إضافة مريض جديد' : 'تعديل بيانات المريض'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(
            controller: _nameController,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'اسم المريض')),
        const SizedBox(height: 12),
        TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'رقم الهاتف')),
      ]),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء')),
        FilledButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) return;
            final phone = _phoneController.text.trim();
            Navigator.pop(
              context,
              _PatientRecord(
                _initialsFor(name),
                name,
                phone.isEmpty ? 'لا يوجد رقم هاتف' : phone,
                'أضيف الآن',
                AppColors.teal,
              ),
            );
          },
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}

String _initialsFor(String name) => name
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => part.substring(0, 1))
    .join();

class _PatientRecord {
  final String initials, name, phone, detail;
  final Color color;
  const _PatientRecord(
      this.initials, this.name, this.phone, this.detail, this.color);
}

class AppointmentsPage extends StatelessWidget {
  final List<ClinicAppointment> appointments;
  final ValueChanged<ClinicAppointment> onEditAppointment;
  final ValueChanged<ClinicAppointment> onDeleteAppointment;
  const AppointmentsPage({
    super.key,
    required this.appointments,
    required this.onEditAppointment,
    required this.onDeleteAppointment,
  });
  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.all(20), children: [
        const _DateStrip(),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('مواعيد السبت، ٢١ نوفمبر',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          Text('${appointments.length} مواعيد',
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ]),
        const SizedBox(height: 12),
        ...appointments.map((appointment) => _AppointmentTile(
              time: appointment.time,
              name: appointment.patientName,
              treatment: appointment.treatment,
              color: appointment.color,
              onEdit: () => onEditAppointment(appointment),
              onDelete: () => onDeleteAppointment(appointment),
            )),
      ]);
}

class ReportsPage extends StatelessWidget {
  final List<ClinicAppointment> appointments;

  const ReportsPage({super.key, required this.appointments});

  @override
  Widget build(BuildContext context) {
    const monthlyCollections = [
      _ReportMonth('سبتمبر', 15950),
      _ReportMonth('أكتوبر', 18300),
      _ReportMonth('نوفمبر', 12400),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF123B52), Color(0xFF1C6073)],
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'تحصيلات نوفمبر',
                style: TextStyle(
                  color: Color(0xFFC7DDE3),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '١٢٬٤٠٠ ج.م',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'مقارنة التحصيلات',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            children: monthlyCollections
                .map(
                  (data) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(data.month),
                            Text(
                              '${_arabicDigits(data.amount)} ج.م',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: data.amount / 18300,
                            minHeight: 8,
                            backgroundColor: AppColors.mint,
                            valueColor: const AlwaysStoppedAnimation(
                              AppColors.teal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'ملخص العمل',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ReportSummaryCard(
                title: 'مواعيد اليوم',
                value: '${appointments.length}',
                icon: Icons.calendar_today_rounded,
                color: AppColors.teal,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: _ReportSummaryCard(
                title: 'زيارات مكتملة',
                value: '٥',
                icon: Icons.check_circle_outline_rounded,
                color: Color(0xFF529A6D),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(
              child: _ReportSummaryCard(
                title: 'حالات جديدة',
                value: '٣',
                icon: Icons.person_add_alt_1_rounded,
                color: Color(0xFF5D82D1),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _ReportSummaryCard(
                title: 'حالات تنتظر',
                value: '٢',
                icon: Icons.hourglass_top_rounded,
                color: Color(0xFFE89F3C),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReportMonth {
  final String month;
  final int amount;

  const _ReportMonth(this.month, this.amount);
}

class _ReportSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _ReportSummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 21),
              Text(
                _arabicDigits(value),
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const Spacer(),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF123B52), Color(0xFF1C6073)],
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x30123B52),
                  blurRadius: 22,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 42,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 38,
                    backgroundColor: AppColors.mint,
                    foregroundColor: AppColors.teal,
                    child: Icon(Icons.person_rounded, size: 42),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'د. إسلام الفقى',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'طبيب أسنان • مالك العيادة',
                  style: TextStyle(color: Color(0xFFC7DDE3)),
                ),
                const SizedBox(height: 18),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.verified_rounded,
                          color: Color(0xFF9FE1D7), size: 20),
                      SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'حساب العيادة نشط',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'معلومات العيادة',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              children: [
                _SettingTile(
                  icon: Icons.business_outlined,
                  title: 'اسم العيادة',
                  subtitle: 'عيادة الفقى للأسنان',
                  onTap: () => _showAction(context, 'تعديل بيانات العيادة'),
                ),
                const Divider(height: 1, indent: 58, endIndent: 16),
                _SettingTile(
                  icon: Icons.location_on_outlined,
                  title: 'عنوان العيادة',
                  subtitle: 'غير محدد',
                  onTap: () => _showAction(context, 'تعديل عنوان العيادة'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'الإعدادات',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              children: [
                _SettingTile(
                  icon: Icons.notifications_outlined,
                  title: 'التنبيهات والتذكير',
                  subtitle: 'مفعّل',
                  onTap: () => _showAction(context, 'إعداد التنبيهات'),
                ),
                const Divider(height: 1, indent: 58, endIndent: 16),
                _SettingTile(
                  icon: Icons.lock_outline_rounded,
                  title: 'الخصوصية والأمان',
                  onTap: () => _showAction(context, 'إعداد الخصوصية والأمان'),
                ),
                const Divider(height: 1, indent: 58, endIndent: 16),
                _SettingTile(
                  icon: Icons.language_rounded,
                  title: 'اللغة',
                  subtitle: 'العربية',
                  onTap: () => _showAction(context, 'تغيير اللغة'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('تسجيل الخروج'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFCA4B4B),
              side: const BorderSide(color: Color(0xFFF1D0D0)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      );

  void _showAction(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$title قريبًا')),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من تسجيل الخروج من حساب العيادة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFCA4B4B),
            ),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم اختيار تسجيل الخروج')),
      );
    }
  }
}

class _TodayCard extends StatelessWidget {
  final int appointmentCount;
  const _TodayCard({required this.appointmentCount});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF123B52), Color(0xFF1C6073)],
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x30123B52),
                blurRadius: 22,
                offset: Offset(0, 10),
              ),
            ]),
        child: Row(children: [
          CircleAvatar(
              radius: 25,
              backgroundColor: Color(0xFF2B697D),
              child: const Icon(Icons.calendar_month_rounded,
                  color: Colors.white)),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('لديك ${_arabicDigits(appointmentCount)} مواعيد اليوم',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                const Text('تابع جدول اليوم من مكان واحد',
                    style: TextStyle(color: Color(0xFFC7DDE3)))
              ])),
          const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white70, size: 18),
        ]),
      );
}

class _MetricCard extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  const _MetricCard(
      {required this.value,
      required this.label,
      required this.icon,
      required this.color});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F173042),
              blurRadius: 18,
              offset: Offset(0, 7),
            ),
          ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color),
        const SizedBox(height: 14),
        Text(value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.muted))
      ]));
}

class _AppointmentTile extends StatelessWidget {
  final String time, name, treatment;
  final Color color;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  const _AppointmentTile(
      {required this.time,
      required this.name,
      required this.treatment,
      required this.color,
      this.onEdit,
      this.onDelete});
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08173042),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ]),
      child: Row(children: [
        Container(
            width: 4,
            height: 48,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 12),
        CircleAvatar(
            backgroundColor: color.withValues(alpha: .13),
            foregroundColor: color,
            child: Text(name.substring(0, 1),
                style: const TextStyle(fontWeight: FontWeight.w800))),
        const SizedBox(width: 11),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(treatment,
              style: const TextStyle(fontSize: 12, color: AppColors.muted))
        ])),
        const SizedBox(width: 8),
        Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(time,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 12)),
              if (onEdit != null || onDelete != null)
                PopupMenuButton<String>(
                  tooltip: 'خيارات الموعد',
                  padding: EdgeInsets.zero,
                  onSelected: (value) {
                    if (value == 'edit') onEdit?.call();
                    if (value == 'delete') onDelete?.call();
                  },
                  itemBuilder: (context) => [
                    if (onEdit != null)
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(children: [
                          Icon(Icons.edit_outlined, size: 20),
                          SizedBox(width: 8),
                          Text('تعديل'),
                        ]),
                      ),
                    if (onDelete != null)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(children: [
                          Icon(Icons.delete_outline_rounded,
                              size: 20, color: Color(0xFFCA4B4B)),
                          SizedBox(width: 8),
                          Text('حذف',
                              style: TextStyle(color: Color(0xFFCA4B4B))),
                        ]),
                      ),
                  ],
                ),
            ])
      ]));
}

class _SearchBox extends StatelessWidget {
  final ValueChanged<String>? onChanged;
  const _SearchBox({this.onChanged});
  @override
  Widget build(BuildContext context) => TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
          hintText: 'ابحث عن مريض...',
          prefixIcon: const Icon(Icons.search_rounded),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: AppColors.line)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: AppColors.line))));
}

class _PatientTile extends StatelessWidget {
  final String initials, name, detail, phone;
  final Color color;
  final VoidCallback? onTap;
  const _PatientTile(
      {required this.initials,
      required this.name,
      required this.detail,
      required this.phone,
      required this.color,
      this.onTap});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08173042),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: color.withValues(alpha: .15),
                    foregroundColor: color,
                    child: Text(
                      initials,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$detail • $phone',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.muted,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _DateStrip extends StatefulWidget {
  const _DateStrip();

  @override
  State<_DateStrip> createState() => _DateStripState();
}

class _DateStripState extends State<_DateStrip> {
  int _selectedDay = 2;

  @override
  Widget build(BuildContext context) {
    const days = [
      (label: 'خ', date: '٢٨'),
      (label: 'ج', date: '٢٩'),
      (label: 'س', date: '٣٠'),
      (label: 'ح', date: '١'),
      (label: 'ن', date: '٢'),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(days.length, (index) {
        final day = days[index];
        return Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: index == 0 ? 0 : 4,
              end: index == days.length - 1 ? 0 : 4,
            ),
            child: _Day(
              label: day.label,
              date: day.date,
              selected: _selectedDay == index,
              onTap: () => setState(() => _selectedDay = index),
            ),
          ),
        );
      }),
    );
  }
}

class _Day extends StatelessWidget {
  final String label, date;
  final bool selected;
  final VoidCallback onTap;
  const _Day({
    required this.label,
    required this.date,
    required this.onTap,
    this.selected = false,
  });
  @override
  Widget build(BuildContext context) => Material(
        color: selected ? AppColors.teal : Colors.white,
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
                color: selected ? AppColors.teal : AppColors.line,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: selected ? Colors.white70 : AppColors.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _NotificationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _NotificationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: .12),
              foregroundColor: color,
              child: Icon(icon),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  const _SettingTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 5),
          leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: AppColors.teal)),
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: subtitle == null ? null : Text(subtitle!),
          trailing: const Icon(Icons.chevron_left_rounded),
          onTap: onTap,
        ),
      );
}
