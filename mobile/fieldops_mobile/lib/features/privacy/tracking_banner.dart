import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/services/location_ping_service.dart';
import '../../core/theme/app_theme.dart';

/// Shown on every main screen while this phone records its location, and only then.
class TrackingBanner extends StatelessWidget {
  const TrackingBanner({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
        if (!LocationPingService().tracking.value) return const SizedBox.shrink();
        return Container(
          width: double.infinity,
          color: AppColors.primarySurface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [
            const Icon(Icons.my_location, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(TextSpan(children: [
                TextSpan(text: 'tracking_on'.tr, style: const TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: ' · ${'tracking_until_checkout'.tr}'),
              ]), style: const TextStyle(fontSize: 13)),
            ),
          ]),
        );
      });
}
