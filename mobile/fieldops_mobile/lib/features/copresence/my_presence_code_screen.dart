import 'dart:async';

import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/api/api_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/notify.dart';
import 'presence_code.dart';

/// What a worker shows their inspector for a proxy punch: a QR code and the same
/// six digits, changing every 30 seconds. The code proves this phone is present.
class MyPresenceCodeScreen extends StatefulWidget {
  const MyPresenceCodeScreen({super.key});

  @override
  State<MyPresenceCodeScreen> createState() => _MyPresenceCodeScreenState();
}

class _MyPresenceCodeScreenState extends State<MyPresenceCodeScreen> {
  PresenceKeyDto? _key;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _load();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final key = (await Get.find<ApiService>().attendance.attendanceControllerPresenceKey()).data;
      if (mounted) setState(() => _key = key);
    } catch (e) {
      Notify.failure(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final key = _key;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('presence_code_title'.tr)),
      body: key == null
          ? const Center(child: CircularProgressIndicator())
          : Builder(builder: (context) {
              final period = key.periodSeconds.toInt();
              final now = DateTime.now().toUtc();
              final code = PresenceCode.forWindow(
                PresenceCode.decodeKey(key.key),
                PresenceCode.windowAt(now, period),
                key.digits.toInt(),
              );
              final elapsed = (now.millisecondsSinceEpoch ~/ 1000) % period;
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.all(12),
                        child: QrImageView(data: code, size: 240),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '${code.substring(0, 3)} ${code.substring(3)}',
                        style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 4,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(value: 1 - elapsed / period),
                      const SizedBox(height: 16),
                      Text('presence_code_help'.tr, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              );
            }),
    );
  }
}
