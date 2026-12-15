import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/api/api_failure.dart';
import '../../core/api/api_service.dart';
import '../../core/controllers/auth_controller.dart';
import '../../core/theme/app_theme.dart';
import 'presence_code.dart';
import 'presence_key_store.dart';

/// What a worker shows their inspector for a proxy punch: a QR code and the same
/// six digits, changing every 30 seconds. The code proves this phone is present.
/// After the first time it also works without internet, from the saved key.
class MyPresenceCodeScreen extends StatefulWidget {
  /// Tests pass a store in memory.
  final PresenceKeyStore? store;
  const MyPresenceCodeScreen({super.key, this.store});

  @override
  State<MyPresenceCodeScreen> createState() => _MyPresenceCodeScreenState();
}

class _MyPresenceCodeScreenState extends State<MyPresenceCodeScreen> {
  late final PresenceKeyStore _store = widget.store ?? PresenceKeyStore();
  PresenceKey? _key;
  ApiFailure? _failure;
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
    if (_failure != null) setState(() => _failure = null);
    final me = Get.find<AuthController>().staffId;
    final saved = me == null ? null : await _store.read(me);
    if (mounted && saved != null) setState(() => _key = saved);
    try {
      final dto = (await Get.find<ApiService>().attendance.attendanceControllerPresenceKey()).data!;
      final key = PresenceKey(
        key: dto.key,
        periodSeconds: dto.periodSeconds.toInt(),
        digits: dto.digits.toInt(),
      );
      if (mounted) setState(() => _key = key);
      if (me != null) await _store.save(me, key);
    } catch (e) {
      // With a key on the screen the code is still good, so there is nothing to report.
      if (mounted && _key == null) setState(() => _failure = ApiFailure.from(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final key = _key;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('presence_code_title'.tr)),
      body: key == null
          ? Center(
              child: _failure == null
                  ? const CircularProgressIndicator()
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _failure!.message(AuthController.lang),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 24),
                          FilledButton.icon(
                            onPressed: _load,
                            icon: const Icon(Icons.refresh),
                            label: Text('retry'.tr),
                          ),
                        ],
                      ),
                    ),
            )
          : Builder(builder: (context) {
              final period = key.periodSeconds;
              final now = DateTime.now().toUtc();
              final code = PresenceCode.forWindow(
                PresenceCode.decodeKey(key.key),
                PresenceCode.windowAt(now, period),
                key.digits,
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
