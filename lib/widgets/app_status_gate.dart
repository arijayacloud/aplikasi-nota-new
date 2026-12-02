import 'package:flutter/material.dart';

import '../services/app_status_service.dart';

/// Menahan seluruh aplikasi sampai server menyatakan `active: true`.
/// Bila tidak aktif atau status tidak bisa dipastikan, aplikasi tidak dijalankan.
class AppStatusGate extends StatefulWidget {
  final Widget child;
  final AppStatusChecker checker;

  const AppStatusGate({super.key, required this.child, required this.checker});

  @override
  State<AppStatusGate> createState() => _AppStatusGateState();
}

class _AppStatusGateState extends State<AppStatusGate> {
  late Future<AppStatus> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.checker();
  }

  void _retry() {
    setState(() => _future = widget.checker());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppStatus>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const _GateScaffold(
            icon: null,
            title: 'Memeriksa status aplikasi...',
            loading: true,
          );
        }

        if (snap.hasError) {
          return _GateScaffold(
            icon: Icons.wifi_off_rounded,
            title: 'Tidak dapat memeriksa status aplikasi',
            message:
                'Pastikan perangkat terhubung ke internet, lalu coba lagi.',
            onRetry: _retry,
          );
        }

        final status = snap.data!;
        if (status.active) return widget.child;

        return _GateScaffold(
          icon: Icons.lock_outline_rounded,
          title: 'Aplikasi sedang tidak aktif',
          message: status.redirectUrl == null
              ? 'Silakan hubungi penyedia aplikasi untuk mengaktifkannya.'
              : 'Silakan hubungi penyedia aplikasi atau buka:\n${status.redirectUrl}',
          onRetry: _retry,
        );
      },
    );
  }
}

class _GateScaffold extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? message;
  final bool loading;
  final VoidCallback? onRetry;

  const _GateScaffold({
    required this.icon,
    required this.title,
    this.message,
    this.loading = false,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (loading)
                  const CircularProgressIndicator()
                else
                  Icon(icon, size: 56, color: cs.primary),
                const SizedBox(height: 20),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (message != null) ...[
                  const SizedBox(height: 10),
                  SelectableText(
                    message!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ],
                if (onRetry != null) ...[
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
