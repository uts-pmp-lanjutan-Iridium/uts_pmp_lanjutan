import 'package:flutter/material.dart';

import '../services/platform_service.dart';

/// Layar pembuka yang mengecek koneksi, baterai, dan info perangkat via Platform Channel
/// sebelum meneruskan pengguna ke halaman utama / autentikasi.
class SplashScreen extends StatefulWidget {
  final Widget nextScreen;
  final PlatformService? platformService;
  final Duration transitionDelay;

  const SplashScreen({
    super.key,
    required this.nextScreen,
    this.platformService,
    this.transitionDelay = const Duration(milliseconds: 2200),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final PlatformService _platformService;
  bool _isChecking = true;
  ConnectionStatus? _status;

  @override
  void initState() {
    super.initState();
    _platformService = widget.platformService ?? PlatformService();
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    if (mounted) {
      setState(() {
        _isChecking = true;
      });
    }

    final status = await _platformService.checkConnection();
    if (!mounted) return;

    setState(() {
      _status = status;
      _isChecking = false;
    });

    if (status.isConnected) {
      await Future<void>.delayed(widget.transitionDelay);
      if (!mounted) return;
      _goToNextScreen();
    }
  }

  void _goToNextScreen() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => widget.nextScreen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(
                      Icons.storefront_rounded,
                      size: 44,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Inventaris Warung',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Manajemen Stok & Referensi Harga Pasar',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: _buildStatusContent(scheme, textTheme),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusContent(ColorScheme scheme, TextTheme textTheme) {
    if (_isChecking) {
      return Column(
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(height: 14),
          Text(
            'Memeriksa koneksi & perangkat...',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      );
    }

    final status = _status;
    if (status != null && status.isConnected) {
      return Column(
        children: [
          const Icon(
            Icons.wifi_rounded,
            size: 36,
            color: Color(0xFF15803D),
          ),
          const SizedBox(height: 10),
          Text(
            'Terhubung (${status.connectionType})',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF15803D),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Memuat aplikasi...',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          _buildDeviceInfoSection(status, scheme, textTheme),
        ],
      );
    }

    return Column(
      children: [
        Icon(
          Icons.wifi_off_rounded,
          size: 36,
          color: scheme.error,
        ),
        const SizedBox(height: 10),
        Text(
          'Tidak ada koneksi internet',
          textAlign: TextAlign.center,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.error,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          status?.errorMessage ??
              'Periksa koneksi Wi-Fi atau data seluler Anda, lalu coba lagi.',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (status != null) _buildDeviceInfoSection(status, scheme, textTheme),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _checkConnection,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Coba Lagi'),
        ),
        if (status?.errorMessage != null) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: _goToNextScreen,
            child: const Text('Lanjutkan'),
          ),
        ],
      ],
    );
  }

  Widget _buildDeviceInfoSection(
    ConnectionStatus status,
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    final hasBattery = status.batteryLevel != null;
    final hasDevice = status.deviceName != null;
    if (!hasBattery && !hasDevice) {
      return const SizedBox.shrink();
    }

    final deviceLabel = status.androidVersion != null
        ? '${status.deviceName} (${status.androidVersion})'
        : status.deviceName ?? '-';

    return Column(
      children: [
        const SizedBox(height: 14),
        const Divider(height: 1),
        const SizedBox(height: 12),
        if (hasBattery)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.battery_std_rounded,
                size: 18,
                color: scheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'Baterai: ${status.batteryLevel}%',
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        if (hasBattery && hasDevice) const SizedBox(height: 6),
        if (hasDevice)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.smartphone_rounded,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  deviceLabel,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
