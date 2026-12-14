import 'dart:convert';
import 'dart:io';

import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/api_failure.dart';
import '../../core/api/api_service.dart';
import '../../core/services/face_liveness.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/notify.dart';

/// An inspector adds face photos of a worker who reports to them. The server
/// refuses until the worker has agreed to the privacy notice, and tells the ward
/// inspector about every photo. Only the cropped face is sent.
class EnrolFaceScreen extends StatefulWidget {
  final StaffProfileDto worker;

  /// Takes one photo and returns the cropped face; null when cancelled.
  final Future<Uint8List?> Function() takePhoto;

  const EnrolFaceScreen({super.key, required this.worker, this.takePhoto = photographFace});

  @override
  State<EnrolFaceScreen> createState() => _EnrolFaceScreenState();
}

class _EnrolFaceScreenState extends State<EnrolFaceScreen> {
  FaceApi get _face => Get.find<ApiService>().face;
  FaceEnrolmentListDto? _photos;
  bool _loadFailed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loadFailed) setState(() => _loadFailed = false);
    try {
      final res = await _face.faceControllerListEnrolments(staffId: widget.worker.id);
      if (mounted) setState(() => _photos = res.data);
    } catch (e) {
      Notify.failure(e);
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Future<void> _add() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final face = await widget.takePhoto();
      if (face == null) return;
      await _face.faceControllerEnrol(
        createFaceEnrolmentDto: CreateFaceEnrolmentDto((b) => b
          ..staffId = widget.worker.id
          ..imageBase64 = base64Encode(face)),
      );
      Notify.ok('worker_face_added'.tr);
      await _load();
    } catch (e) {
      Notify.failure(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photos = _photos;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('worker_face_title'.tr)),
      body: SafeArea(
        child: photos == null
            ? Center(
                child: _loadFailed
                    ? IconButton(iconSize: 40, onPressed: _load, icon: const Icon(Icons.refresh))
                    : const CircularProgressIndicator(),
              )
            : _content(photos),
      ),
    );
  }

  Widget _content(FaceEnrolmentListDto photos) {
    final count = photos.items.length;
    final full = photos.remaining <= 0;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Icon(
          count > 0 ? Icons.check_circle : Icons.face,
          size: 64,
          color: count > 0 ? AppColors.success : null,
        ),
        const SizedBox(height: 12),
        Text(
          '${widget.worker.fullName} (${widget.worker.employeeCode})',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          count == 0 ? 'worker_face_none'.tr : 'worker_face_count'.trParams({'count': '$count'}),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        Text('1. ${'worker_next_sign_in'.tr}'),
        const SizedBox(height: 6),
        Text('2. ${'worker_face_help'.tr}'),
        const SizedBox(height: 24),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: _busy || full ? null : _add,
          icon: _busy
              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.photo_camera),
          label: Text((full ? 'worker_face_full' : 'worker_face_take').tr),
        ),
      ],
    );
  }
}

/// Back camera, one clear face, cropped like a punch photo. The full photo is
/// deleted from the phone straight away.
Future<Uint8List?> photographFace() async {
  final photo = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1600, imageQuality: 90);
  if (photo == null) return null;
  final detector = FaceDetector(options: FaceDetectorOptions(minFaceSize: 0.2));
  try {
    final faces = await detector.processImage(InputImage.fromFilePath(photo.path));
    if (faces.length != 1) throw const ApiFailure(code: 'FACE_ENROL_PHOTO_UNUSABLE');
    final r = faces.first.boundingBox;
    final bytes = await photo.readAsBytes();
    final face = await compute(_crop, (bytes, FaceBox(r.left, r.top, r.width, r.height)));
    if (face == null) throw const ApiFailure(code: ApiCodes.faceCaptureFailed);
    return face;
  } finally {
    await detector.close();
    try {
      await File(photo.path).delete();
    } catch (_) {}
  }
}

Uint8List? _crop((Uint8List, FaceBox) job) => FaceCrop.fromJpeg(job.$1, job.$2);
