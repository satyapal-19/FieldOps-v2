import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/liveness_coach.dart';
import '../../../core/theme/app_theme.dart';

/// The face scan: camera in a circle guide, and one large instruction with a
/// picture, the same one the voice is speaking.
class FaceScanView extends StatelessWidget {
  final CameraController? camera;
  final String promptKey;
  final int completed;
  final int total;
  final bool capturing;

  /// Back camera (inspector scanning a team member): the picture is not mirrored,
  /// so the person's left is on the right of the screen.
  final bool mirrored;

  const FaceScanView({
    super.key,
    required this.camera,
    required this.promptKey,
    required this.completed,
    required this.total,
    required this.capturing,
    this.mirrored = true,
  });

  bool get _problem => promptKey == LivenessCoach.noFace || promptKey == LivenessCoach.manyFaces;

  IconData get _icon {
    if (capturing) return Icons.photo_camera;
    return switch (promptKey) {
      'liveness_blink' => Icons.remove_red_eye,
      'liveness_smile' => Icons.sentiment_very_satisfied,
      'liveness_turn_left' => mirrored ? Icons.arrow_back : Icons.arrow_forward,
      'liveness_turn_right' => mirrored ? Icons.arrow_forward : Icons.arrow_back,
      LivenessCoach.noFace => Icons.face_retouching_off,
      LivenessCoach.manyFaces => Icons.groups,
      _ => Icons.center_focus_strong,
    };
  }

  @override
  Widget build(BuildContext context) {
    final ring = _problem ? AppColors.error : AppColors.primaryTonal;
    final text = capturing ? 'liveness_capturing'.tr : promptKey.tr;
    return Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: Colors.black, child: _Preview(camera: camera)),
              CustomPaint(painter: _CirclePainter(ring: ring)),
              Positioned(
                top: 12,
                left: 16,
                right: 16,
                child: Text(
                  'liveness_why'.tr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          color: _problem ? AppColors.errorSurface : AppColors.surface,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Row(
                  key: ValueKey(text),
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: _problem ? AppColors.error : AppColors.primary,
                      child: Icon(_icon, size: 24, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        text,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _problem ? AppColors.error : AppColors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (total > 1) ...[
                const SizedBox(height: 10),
                _Progress(completed: completed, total: total),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Fills the space without stretching the face (a stretched preview makes it
/// harder to line up, and looks broken).
class _Preview extends StatelessWidget {
  final CameraController? camera;
  const _Preview({required this.camera});

  @override
  Widget build(BuildContext context) {
    final cam = camera;
    if (cam == null || !cam.value.isInitialized) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }
    final size = cam.value.previewSize!;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(width: size.height, height: size.width, child: CameraPreview(cam)),
      ),
    );
  }
}

/// Darkens everything except an oval where the face goes.
class _CirclePainter extends CustomPainter {
  final Color ring;
  const _CirclePainter({required this.ring});

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width * 0.72;
    final height = (width * 1.3).clamp(0.0, size.height * 0.8);
    final oval = Rect.fromCenter(center: size.center(Offset.zero), width: width, height: height);
    final shade = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addOval(oval);
    canvas.drawPath(shade, Paint()..color = Colors.black54);
    canvas.drawOval(
      oval,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = ring,
    );
  }

  @override
  bool shouldRepaint(_CirclePainter old) => old.ring != ring;
}

class _Progress extends StatelessWidget {
  final int completed;
  final int total;
  const _Progress({required this.completed, required this.total});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < total; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(
                i < completed ? Icons.check_circle : Icons.circle_outlined,
                size: 20,
                color: i < completed ? AppColors.success : AppColors.subtle,
              ),
            ),
        ],
      );
}
