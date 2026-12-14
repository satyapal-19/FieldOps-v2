import 'package:test/test.dart';
import 'package:fieldops_api/fieldops_api.dart';


/// tests for PrivacyApi
void main() {
  final instance = FieldopsApi().getPrivacyApi();

  group(PrivacyApi, () {
    // Accept, decline or withdraw; anything but accepting erases my face data
    //
    //Future<ConsentStateDto> privacyControllerAnswer(AnswerPrivacyNoticeDto answerPrivacyNoticeDto) async
    test('test privacyControllerAnswer', () async {
      // TODO
    });

    // My current answer to the privacy notice
    //
    //Future<ConsentStateDto> privacyControllerMine() async
    test('test privacyControllerMine', () async {
      // TODO
    });

    // A person's current answer (needed before face enrolment)
    //
    //Future<ConsentStateDto> privacyControllerOf(String staffId) async
    test('test privacyControllerOf', () async {
      // TODO
    });

    // Record a signed paper form, for staff without a phone of their own
    //
    //Future<ConsentStateDto> privacyControllerRecordPaper(String staffId, RecordPaperConsentDto recordPaperConsentDto) async
    test('test privacyControllerRecordPaper', () async {
      // TODO
    });

  });
}
