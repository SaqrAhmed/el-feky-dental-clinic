import 'package:flutter/widgets.dart';

import 'clinic_services.dart';

/// Gives every screen access to [ClinicServices].
class ClinicScope extends InheritedWidget {
  const ClinicScope({super.key, required this.services, required super.child});

  final ClinicServices services;

  static ClinicServices of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ClinicScope>();
    assert(scope != null, 'ClinicScope missing above this widget');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(ClinicScope oldWidget) =>
      services != oldWidget.services;
}
