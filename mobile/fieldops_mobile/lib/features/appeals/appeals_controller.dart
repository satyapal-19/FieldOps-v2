import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../core/api/api_service.dart';
import '../../core/controllers/auth_controller.dart';

/// Corrections waiting for this supervisor, oldest first. Inspectors have no web
/// sign-in, so this is where a worker's appeal gets its first answer.
class AppealsController extends GetxController {
  ApiService get _api => Get.find<ApiService>();
  AuthController get _auth => Get.find<AuthController>();

  final RxList<RegularizationRequestDto> waiting = RxList();
  final names = <String, String>{}.obs;
  final total = 0.obs;
  final loading = false.obs;

  int get overdue => waiting.where((r) => r.isOverdue).length;

  @override
  void onInit() {
    super.onInit();
    ever(_auth.profile, (_) => load());
    load();
  }

  Future<void> load() async {
    if (!_auth.isSupervisor || _auth.staffId == null) {
      waiting.clear();
      total.value = 0;
      return;
    }
    loading.value = true;
    try {
      final page = (await _api.leave.leaveControllerListRegularizations(
        status: 'PENDING',
        toReview: true,
        pageSize: 100,
      ))
          .data!;
      final ids = page.items.map((r) => r.staffId).toSet();
      if (ids.isNotEmpty) {
        final people = (await _api.staff.staffAdminControllerList(ids: ids.join(','), pageSize: 100)).data!;
        names.assignAll({for (final p in people.items) p.id: '${p.fullName} (${p.employeeCode})'});
      }
      waiting.assignAll(page.items);
      total.value = page.total.toInt();
    } catch (e) {
      debugPrint('Corrections to review: $e');
    } finally {
      loading.value = false;
    }
  }

  /// Throws what the server said, for the screen to show.
  Future<void> decide(RegularizationRequestDto r, {required bool approve, String? note}) async {
    await _api.leave.leaveControllerReviewRegularization(
      id: r.id,
      reviewRequestDto: ReviewRequestDto((b) => b
        ..expectedVersion = r.version
        ..decision = approve ? ReviewRequestDtoDecisionEnum.APPROVED : ReviewRequestDtoDecisionEnum.REJECTED
        ..note = note),
    );
    await load();
  }
}
