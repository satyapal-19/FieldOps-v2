import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/api/api_service.dart';
import '../../core/controllers/auth_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/notify.dart';
import '../attendance/attendance_rules.dart';
import '../attendance/screens/checkin_flow_screen.dart';
import 'add_worker_screen.dart';
import 'enrol_face_screen.dart';

class _Member {
  final StaffProfileDto person;
  final AttendanceLogDto? log;
  const _Member(this.person, this.log);

  bool get checkedIn => log?.checkin != null;
  bool get checkedOut => log?.checkout != null;
}

/// An inspector's team for today, with a proxy check-in or check-out for anyone
/// who cannot punch for themselves. The worker's rolling code proves they are there.
class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  ApiService get _api => Get.find<ApiService>();
  List<_Member>? _team;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final me = Get.find<AuthController>().staffId;
    final date = AttendanceRules.istDate(DateTime.now().toUtc());
    try {
      final placed = (await _api.rosters.rostersControllerListAssignments(
        date: date,
        inspectorId: me,
        isApproved: true,
        pageSize: 100,
      ))
          .data!
          .items
          .where((a) => a.staffId != me)
          .map((a) => a.staffId)
          .toList();
      if (placed.isEmpty) {
        if (mounted) setState(() => _team = const []);
        return;
      }
      final people = (await _api.staff.staffAdminControllerList(ids: placed.join(','), pageSize: 100)).data!.items;
      final logs = (await _api.attendance.attendanceControllerList(from: date, to: date, pageSize: 200)).data!.items;
      final byStaff = {for (final l in logs) l.staffId: l};
      if (mounted) setState(() => _team = [for (final p in people) _Member(p, byStaff[p.id])]);
    } catch (e) {
      Notify.failure(e);
      if (mounted) setState(() => _team = const []);
    }
  }

  Future<void> _proxy(_Member member) async {
    // The worker's code changes every 30 seconds, so trying again means a new scan.
    bool? again = true;
    while (again == true) {
      final code = await Get.to<String>(() => const _ScanCodeScreen());
      if (code == null) break;
      again = await Get.to<bool>(() => CheckInFlowScreen(
            isCheckOut: member.checkedIn,
            proxyStaffId: member.person.id,
            presenceCode: code,
          ));
    }
    if (mounted) _load();
  }

  Future<void> _addWorker() async {
    await Get.to<bool>(() => const AddWorkerScreen());
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final team = _team;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('my_team'.tr)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addWorker,
        icon: const Icon(Icons.person_add_alt_1),
        label: Text('add_worker'.tr),
      ),
      body: team == null
          ? const Center(child: CircularProgressIndicator())
          : team.isEmpty
              ? Center(child: Text('team_empty'.tr))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: 88), // the button must not cover a row
                    itemCount: team.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final m = team[i];
                      return ListTile(
                        // Someone else's worker can be on the team for a day; only their own inspector enrols them.
                        leading: m.person.reportsToId == Get.find<AuthController>().staffId
                            ? IconButton(
                                tooltip: 'worker_face_title'.tr,
                                icon: const Icon(Icons.face_retouching_natural),
                                onPressed: () => Get.to<void>(() => EnrolFaceScreen(worker: m.person)),
                              )
                            : const SizedBox(width: 48),
                        tileColor: AppColors.surface,
                        title: Text(m.person.fullName),
                        subtitle: Text(
                          m.log == null ? 'status_not_marked'.tr : 'status_${m.log!.status.name}'.tr,
                        ),
                        trailing: m.checkedOut
                            ? const Icon(Icons.check_circle, color: AppColors.success)
                            : TextButton(
                                onPressed: () => _proxy(m),
                                child: Text(m.checkedIn ? 'check_out'.tr : 'check_in'.tr),
                              ),
                      );
                    },
                  ),
                ),
    );
  }
}

/// Scans the worker's QR code, or takes the six digits by hand if the camera cannot.
class _ScanCodeScreen extends StatefulWidget {
  const _ScanCodeScreen();

  @override
  State<_ScanCodeScreen> createState() => _ScanCodeScreenState();
}

class _ScanCodeScreenState extends State<_ScanCodeScreen> {
  final _typed = TextEditingController();
  bool _done = false;

  static bool _valid(String? code) => code != null && RegExp(r'^\d{6}$').hasMatch(code);

  void _finish(String code) {
    if (_done) return;
    _done = true;
    Get.back<String>(result: code);
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('scan_presence_code'.tr)),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              onDetect: (capture) {
                for (final b in capture.barcodes) {
                  if (_valid(b.rawValue)) return _finish(b.rawValue!);
                }
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _typed,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: InputDecoration(labelText: 'presence_code_type'.tr, counterText: ''),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: () {
                    if (_valid(_typed.text.trim())) _finish(_typed.text.trim());
                  },
                  child: Text('continue_btn'.tr),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
