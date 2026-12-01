/// Arabic-friendly formatting helpers (digits, months, weekdays, time, money).
const _arabicDigitChars = '٠١٢٣٤٥٦٧٨٩';

String arabicDigits(Object value) {
  final text = value.toString();
  final buffer = StringBuffer();
  for (final unit in text.codeUnits) {
    if (unit >= 0x30 && unit <= 0x39) {
      buffer.write(_arabicDigitChars[unit - 0x30]);
    } else {
      buffer.writeCharCode(unit);
    }
  }
  return buffer.toString();
}

/// Converts Arabic-Indic digits to Latin ones (for searching and parsing).
String latinDigits(String text) {
  final buffer = StringBuffer();
  for (final unit in text.codeUnits) {
    if (unit >= 0x0660 && unit <= 0x0669) {
      buffer.writeCharCode(0x30 + unit - 0x0660);
    } else if (unit >= 0x06F0 && unit <= 0x06F9) {
      buffer.writeCharCode(0x30 + unit - 0x06F0);
    } else {
      buffer.writeCharCode(unit);
    }
  }
  return buffer.toString();
}

const _months = [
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

const _weekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const _weekdayLetters = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];

String arabicMonth(int month) => _months[month - 1];

/// [weekday] follows [DateTime.weekday] (Monday = 1 ... Sunday = 7).
String arabicWeekday(int weekday) => _weekdays[weekday - 1];

String arabicWeekdayLetter(int weekday) => _weekdayLetters[weekday - 1];

/// Midnight at the start of [d]'s local day.
DateTime dayStart(DateTime d) => DateTime(d.year, d.month, d.day);

/// Midnight at the start of the day after [d].
DateTime nextDay(DateTime d) => DateTime(d.year, d.month, d.day + 1);

DateTime monthStart(DateTime d) => DateTime(d.year, d.month);

DateTime nextMonth(DateTime d) => DateTime(d.year, d.month + 1);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Plain amount with currency, e.g. `1850 ج.م`.
String formatMoney(int amount) => '$amount ج.م';

/// e.g. `٠٩:٣٠ ص`.
String formatTime(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  final period = t.hour < 12 ? 'ص' : 'م';
  return arabicDigits('${h.toString().padLeft(2, '0')}:$m $period');
}

/// e.g. `٢١ نوفمبر`.
String formatDayMonth(DateTime d) =>
    '${arabicDigits(d.day)} ${arabicMonth(d.month)}';

/// e.g. `السبت، ٢١ نوفمبر`.
String formatDayLabel(DateTime d) =>
    '${arabicWeekday(d.weekday)}، ${formatDayMonth(d)}';

/// e.g. `السبت، ٢١ نوفمبر ٢٠٢٦`.
String formatFullDate(DateTime d) =>
    '${formatDayLabel(d)} ${arabicDigits(d.year)}';

/// e.g. `نوفمبر ٢٠٢٦`.
String formatMonthYear(DateTime d) =>
    '${arabicMonth(d.month)} ${arabicDigits(d.year)}';

/// Arabic count phrase for appointments, e.g. `٤ مواعيد`, `موعد واحد`.
String appointmentCountPhrase(int n) {
  if (n == 0) return 'لا توجد مواعيد';
  if (n == 1) return 'موعد واحد';
  if (n == 2) return 'موعدان';
  if (n <= 10) return '${arabicDigits(n)} مواعيد';
  return '${arabicDigits(n)} موعدًا';
}
