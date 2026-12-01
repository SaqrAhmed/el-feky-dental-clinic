import 'package:flutter/material.dart';

import '../data/clinic_scope.dart';
import '../models/models.dart';
import '../utils/format.dart';
import 'common.dart';
import 'sheets.dart';
import 'tiles.dart';

/// Runs the action picked in an appointment's menu.
Future<void> handleAppointmentAction(
  BuildContext context,
  AppointmentDetails details,
  AppointmentMenuAction action,
) async {
  final services = ClinicScope.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final id = details.appointment.id!;

  Future<void> setStatus(AppointmentStatus status, String message) async {
    await services.run(() => services.appointments.updateStatus(id, status));
    showSnack(messenger, message);
  }

  switch (action) {
    case AppointmentMenuAction.edit:
      await showAppointmentSheet(
        context,
        existing: details,
        initialDay: dayStart(details.appointment.startAt),
      );
    case AppointmentMenuAction.waiting:
      await setStatus(AppointmentStatus.waiting, 'المريض في الانتظار');
    case AppointmentMenuAction.completed:
      await setStatus(AppointmentStatus.completed, 'تم تسجيل الكشف');
    case AppointmentMenuAction.cancelled:
      await setStatus(AppointmentStatus.cancelled, 'تم إلغاء الموعد');
    case AppointmentMenuAction.delete:
      final ok = await confirmDialog(
        context,
        title: 'حذف الموعد',
        message: 'هل تريد حذف موعد ${details.patientName}؟',
      );
      if (!ok) return;
      await services.run(() => services.appointments.delete(id));
      showSnack(messenger, 'تم حذف الموعد');
  }
}
