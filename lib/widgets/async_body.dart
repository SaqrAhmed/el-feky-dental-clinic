import 'package:flutter/material.dart';

import '../data/clinic_scope.dart';
import '../data/clinic_services.dart';
import '../theme/app_theme.dart';

/// Loads data from the database, shows a loading state, an error state with
/// retry, and reloads whenever a write happens or [reloadKey] changes.
class AsyncBody<T> extends StatefulWidget {
  const AsyncBody({
    super.key,
    required this.load,
    required this.builder,
    this.reloadKey,
  });

  final Future<T> Function(ClinicServices services) load;
  final Widget Function(BuildContext context, T data) builder;
  final Object? reloadKey;

  @override
  State<AsyncBody<T>> createState() => _AsyncBodyState<T>();
}

class _AsyncBodyState<T> extends State<AsyncBody<T>> {
  ClinicServices? _services;
  T? _data;
  bool _hasData = false;
  Object? _error;
  int _generation = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final services = ClinicScope.of(context);
    if (!identical(services, _services)) {
      _services?.changes.removeListener(_reload);
      _services = services..changes.addListener(_reload);
      _reload();
    }
  }

  @override
  void didUpdateWidget(AsyncBody<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadKey != widget.reloadKey) _reload();
  }

  @override
  void dispose() {
    _services?.changes.removeListener(_reload);
    super.dispose();
  }

  Future<void> _reload() async {
    final generation = ++_generation;
    try {
      final value = await widget.load(_services!);
      if (!mounted || generation != _generation) return;
      setState(() {
        _data = value;
        _hasData = true;
        _error = null;
      });
    } catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_hasData) return widget.builder(context, _data as T);
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 44, color: AppColors.danger),
              const SizedBox(height: AppSpacing.md),
              const Text('تعذر تحميل البيانات'),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: () {
                  setState(() => _error = null);
                  _reload();
                },
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}
