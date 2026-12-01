import 'package:flutter/material.dart';

import '../data/clinic_scope.dart';
import '../data/settings_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/async_body.dart';
import '../widgets/common.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const clinicName = 'عيادة الفقى للأسنان';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الملف الشخصي')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: AsyncBody<String?>(
              load: (s) => s.settings.get(SettingsRepository.clinicAddressKey),
              builder: (context, address) => _ProfileView(address: address),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({required this.address});

  final String? address;

  static const _unavailable = 'غير متاح بعد';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, AppSpacing.md, AppSpacing.page, 32),
      children: [
        GradientCard(
          child: Column(children: [
            const CircleAvatar(
              radius: 42,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 38,
                backgroundColor: AppColors.tint,
                foregroundColor: AppColors.primary,
                child: Icon(Icons.person_rounded, size: 42),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('د. إسلام الفقى',
                style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
            const SizedBox(height: 4),
            const Text('طبيب أسنان • مالك العيادة',
                style: TextStyle(color: AppColors.onDarkMuted)),
          ]),
        ),
        const SizedBox(height: AppSpacing.xxl),
        const SectionTitle('معلومات العيادة'),
        const SizedBox(height: 10),
        Card(
          child: Column(children: [
            const SettingTile(
              icon: Icons.business_outlined,
              title: 'اسم العيادة',
              subtitle: ProfilePage.clinicName,
            ),
            const Divider(height: 1, indent: 58, endIndent: 16),
            SettingTile(
              icon: Icons.location_on_outlined,
              title: 'عنوان العيادة',
              subtitle: address ?? 'غير محدد، اضغط للإضافة',
              onTap: () => _editAddress(context),
            ),
          ]),
        ),
        const SizedBox(height: 22),
        const SectionTitle('الإعدادات'),
        const SizedBox(height: 10),
        Card(
          child: Column(children: [
            SettingTile(
              icon: Icons.notifications_outlined,
              title: 'التنبيهات والتذكير',
              subtitle: _unavailable,
              onTap: () => _showUnavailable(context, 'التنبيهات والتذكير'),
            ),
            const Divider(height: 1, indent: 58, endIndent: 16),
            SettingTile(
              icon: Icons.lock_outline_rounded,
              title: 'الخصوصية والأمان',
              subtitle: _unavailable,
              onTap: () => _showUnavailable(context, 'الخصوصية والأمان'),
            ),
            const Divider(height: 1, indent: 58, endIndent: 16),
            SettingTile(
              icon: Icons.language_rounded,
              title: 'اللغة',
              subtitle: 'العربية (لا توجد لغات أخرى حاليًا)',
              onTap: () => _showUnavailable(context, 'تغيير اللغة'),
            ),
          ]),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'بيانات العيادة محفوظة على هذا الجهاز فقط.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  void _showUnavailable(BuildContext context, String feature) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(feature),
        content: const Text('هذه الميزة غير متاحة بعد وستضاف في تحديث قادم.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('حسنًا'),
          ),
        ],
      ),
    );
  }

  Future<void> _editAddress(BuildContext context) async {
    final services = ClinicScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _AddressDialog(initial: address ?? ''),
    );
    if (value == null) return;
    await services.run(() =>
        services.settings.set(SettingsRepository.clinicAddressKey, value));
    showSnack(messenger, 'تم حفظ عنوان العيادة');
  }
}

class _AddressDialog extends StatefulWidget {
  const _AddressDialog({required this.initial});

  final String initial;

  @override
  State<_AddressDialog> createState() => _AddressDialogState();
}

class _AddressDialogState extends State<_AddressDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('عنوان العيادة'),
        content: TextField(
          controller: _controller,
          autofocus: true,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'العنوان'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء')),
          FilledButton(
              onPressed: () => Navigator.pop(context, _controller.text),
              child: const Text('حفظ')),
        ],
      );
}
