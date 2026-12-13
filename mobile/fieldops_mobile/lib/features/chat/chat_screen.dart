import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart' show MultipartFile;
import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide MultipartFile;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';

import '../../core/api/api_service.dart';
import '../../core/controllers/auth_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/notify.dart';

/// One conversation: text, photos and voice notes. Newest messages poll in;
/// every send carries a client UUID, so a retry never posts twice.
class ChatScreen extends StatefulWidget {
  final ConversationDto conversation;
  final String title;
  const ChatScreen({super.key, required this.conversation, required this.title});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const _uuid = Uuid();
  static const refreshEvery = Duration(seconds: 10);

  ApiService get _api => Get.find<ApiService>();
  String? get _me => Get.find<AuthController>().staffId;

  final _text = TextEditingController();
  final _recorder = AudioRecorder();
  BuiltList<MessageDto> _messages = BuiltList();
  Timer? _timer;
  bool _sending = false;
  DateTime? _recordingSince;

  bool get _canPost => widget.conversation.canPost && !widget.conversation.archived;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(refreshEvery, (_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _text.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final items = (await _api.chat.chatControllerMessages(id: widget.conversation.id)).data!;
      final hadNew = items.isNotEmpty && (_messages.isEmpty || items.first.id != _messages.first.id);
      if (mounted) setState(() => _messages = items);
      if (hadNew) await _api.chat.chatControllerRead(id: widget.conversation.id);
    } catch (e) {
      debugPrint('Chat refresh: $e');
    }
  }

  Future<void> _send(SendMessageDtoTypeEnum type, {String? text, String? uploadId, int? durationSec}) async {
    final dto = SendMessageDto((b) => b
      ..clientUuid = _uuid.v4()
      ..type = type
      ..text = text
      ..uploadId = uploadId
      ..durationSec = durationSec);
    setState(() => _sending = true);
    try {
      await _api.chat.chatControllerSend(id: widget.conversation.id, sendMessageDto: dto);
      await _load();
    } catch (e) {
      Notify.failure(e);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _sendText() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    _text.clear();
    await _send(SendMessageDtoTypeEnum.TEXT, text: text);
  }

  Future<String> _upload(String path, String kind, String filename) async {
    final res = await _api.uploads.uploadsControllerUpload(
      file: await MultipartFile.fromFile(path, filename: filename),
      clientUuid: _uuid.v4(),
      kind: kind,
    );
    return res.data!.id;
  }

  Future<void> _sendPhoto() async {
    final photo = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 70, maxWidth: 1280);
    if (photo == null) return;
    setState(() => _sending = true);
    try {
      final id = await _upload(photo.path, 'TASK_PHOTO', 'photo.jpg');
      await _send(SendMessageDtoTypeEnum.IMAGE, uploadId: id);
    } catch (e) {
      Notify.failure(e);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _toggleRecording() async {
    if (_recordingSince == null) {
      if (!await _recorder.hasPermission()) {
        Notify.warn('chat_mic_permission'.tr);
        return;
      }
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 32000), path: path);
      setState(() => _recordingSince = DateTime.now());
      return;
    }
    final since = _recordingSince!;
    setState(() => _recordingSince = null);
    final path = await _recorder.stop();
    if (path == null) return;
    setState(() => _sending = true);
    try {
      final id = await _upload(path, 'VOICE_NOTE', 'voice.m4a');
      final seconds = DateTime.now().difference(since).inSeconds.clamp(1, 600);
      await _send(SendMessageDtoTypeEnum.VOICE, uploadId: id, durationSec: seconds);
    } catch (e) {
      Notify.failure(e);
    } finally {
      await File(path).delete().catchError((Object _) => File(path));
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, i) => _Bubble(message: _messages[i], mine: _messages[i].senderId == _me),
            ),
          ),
          if (_canPost)
            SafeArea(
              top: false,
              child: Container(
                color: AppColors.surface,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.photo_camera_outlined),
                      onPressed: _sending || _recordingSince != null ? null : _sendPhoto,
                    ),
                    IconButton(
                      icon: Icon(
                        _recordingSince == null ? Icons.mic_none : Icons.stop_circle,
                        color: _recordingSince == null ? null : AppColors.error,
                      ),
                      onPressed: _sending ? null : _toggleRecording,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _text,
                        enabled: _recordingSince == null,
                        minLines: 1,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: _recordingSince == null ? 'chat_type_message'.tr : 'chat_recording'.tr,
                          isDense: true,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send, color: AppColors.primary),
                      onPressed: _sending || _recordingSince != null ? null : _sendText,
                    ),
                  ],
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text('chat_read_only'.tr, style: const TextStyle(color: AppColors.subtle)),
            ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final MessageDto message;
  final bool mine;
  const _Bubble({required this.message, required this.mine});

  @override
  Widget build(BuildContext context) {
    final at = message.createdAt.toLocal();
    final time = '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          color: mine ? AppColors.primarySurface : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.type == MessageDtoTypeEnum.IMAGE) _Photo(id: message.id),
            if (message.type == MessageDtoTypeEnum.VOICE) _Voice(message: message),
            if (message.text != null) Text(message.text!),
            const SizedBox(height: 2),
            Text(time, style: const TextStyle(fontSize: 10, color: AppColors.subtle)),
          ],
        ),
      ),
    );
  }
}

Future<Uint8List> _media(String id) async {
  final res = await Get.find<ApiService>().chat.chatControllerMedia(id: id);
  return res.data!;
}

class _Photo extends StatelessWidget {
  final String id;
  const _Photo({required this.id});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _media(id),
      builder: (context, snap) {
        if (snap.hasError) return const Icon(Icons.broken_image_outlined);
        if (!snap.hasData) {
          return const SizedBox(width: 160, height: 120, child: Center(child: CircularProgressIndicator()));
        }
        return ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.memory(snap.data!, width: 220));
      },
    );
  }
}

class _Voice extends StatefulWidget {
  final MessageDto message;
  const _Voice({required this.message});

  @override
  State<_Voice> createState() => _VoiceState();
}

class _VoiceState extends State<_Voice> {
  final _player = AudioPlayer();
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = false);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _player.stop();
      setState(() => _playing = false);
      return;
    }
    try {
      final bytes = await _media(widget.message.id);
      await _player.play(BytesSource(bytes, mimeType: 'audio/mp4'));
      setState(() => _playing = true);
    } catch (e) {
      Notify.failure(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(icon: Icon(_playing ? Icons.stop : Icons.play_arrow), onPressed: _toggle),
        Text('${widget.message.durationSec?.toInt() ?? 0} s'),
      ],
    );
  }
}
