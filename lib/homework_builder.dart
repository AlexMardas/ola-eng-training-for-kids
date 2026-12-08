import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mime/mime.dart';

const _ink = Color(0xff253356);
const _muted = Color(0xff73809b);
const _background = Color(0xfff6f7ff);
const _lilac = Color(0xffece8ff);

class HomeworkBuilder extends StatefulWidget {
  const HomeworkBuilder({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
  });

  final String lessonId;
  final String lessonTitle;

  @override
  State<HomeworkBuilder> createState() => _HomeworkBuilderState();
}

class _HomeworkBuilderState extends State<HomeworkBuilder> {
  final _message = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  Uint8List? _image;
  String? _imageName;
  String? _imageMime;
  String? _error;
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _attach() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.image,
        compressionQuality: 0,
      );
      if (files.isEmpty || !mounted) return;
      final file = files.first;
      final bytes = await file.readAsBytes();
      final mime = lookupMimeType(file.name, headerBytes: bytes);
      if (!mounted) return;
      if (bytes.length > 2000000 ||
          !['image/jpeg', 'image/png', 'image/webp'].contains(mime)) {
        setState(() => _error = 'Choose a JPEG, PNG or WebP image up to 2 MB.');
        return;
      }
      if (_messages.where((m) => m['image'] != null).length >= 2) {
        setState(() => _error = 'This conversation supports up to two photos.');
        return;
      }
      setState(() {
        _image = bytes;
        _imageName = file.name;
        _imageMime = mime;
        _error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not open the image. Please try again.');
      }
    }
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (_sending || (text.isEmpty && _image == null)) return;
    if (_messages.length >= 29 || text.length > 20000) {
      setState(
        () => _error = 'The conversation is too long. Open the lesson again to start a new one.',
      );
      return;
    }
    final current = <String, dynamic>{
      'role': 'user',
      'text': text,
      if (_image != null)
        'image': {'mimeType': _imageMime, 'base64': base64Encode(_image!)},
    };
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final result =
          await FirebaseFunctions.instanceFor(region: 'europe-central2')
              .httpsCallable(
                'homeworkChat',
                options: HttpsCallableOptions(
                  timeout: const Duration(seconds: 120),
                ),
              )
              .call({
                'lessonId': widget.lessonId,
                'messages': [..._messages, current],
              });
      final reply = result.data['reply'];
      if (reply is! String || reply.trim().isEmpty) {
        throw StateError('Empty response');
      }
      if (!mounted) return;
      setState(() {
        _messages.add(current);
        _messages.add({'role': 'assistant', 'text': reply});
        _message.clear();
        _image = null;
        _imageName = null;
        _imageMime = null;
      });
    } on FirebaseFunctionsException catch (e) {
      if (mounted) {
        setState(
          () =>
              _error = e.message ?? 'Could not get a reply. Please try again.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not get a reply. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: _background,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        return SingleChildScrollView(
          padding: EdgeInsets.all(wide ? 40 : 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Homework studio',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Create, review and publish for your students',
                    style: TextStyle(color: _muted),
                  ),
                  const SizedBox(height: 28),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _chatPanel()),
                        const SizedBox(width: 20),
                        Expanded(
                          child: _DraftPanel(lessonTitle: widget.lessonTitle),
                        ),
                      ],
                    )
                  else ...[
                    _chatPanel(),
                    const SizedBox(height: 20),
                    _DraftPanel(lessonTitle: widget.lessonTitle),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
  Widget _chatPanel() => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Create with AI',
          style: TextStyle(
            color: _ink,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Upload an example and describe what to practise.',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 28),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _background,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Text(
            'What shall we practise today?',
            style: TextStyle(color: _ink),
          ),
        ),
        for (final message in _messages) ...[
          const SizedBox(height: 14),
          Align(
            alignment: message['role'] == 'user'
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: message['role'] == 'user' ? _lilac : _background,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message['image'] != null)
                    const Text(
                      'Photo attached',
                      style: TextStyle(color: _muted),
                    ),
                  if ((message['text'] as String).isNotEmpty)
                    SelectableText(
                      message['text'] as String,
                      style: const TextStyle(color: _ink),
                    ),
                ],
              ),
            ),
          ),
        ],
        if (_sending) ...[
          const SizedBox(height: 20),
          const Text('Preparing a reply…', style: TextStyle(color: _muted)),
        ],
        if (_imageName != null) ...[
          const SizedBox(height: 14),
          InputChip(
            label: Text(_imageName!),
            onDeleted: _sending
                ? null
                : () => setState(() {
                    _image = null;
                    _imageName = null;
                    _imageMime = null;
                  }),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 14),
          Text(_error!, style: const TextStyle(color: Colors.red)),
        ],
        const SizedBox(height: 28),
        TextField(
          controller: _message,
          enabled: !_sending,
          minLines: 1,
          maxLines: 5,
          decoration: InputDecoration(
            filled: true,
            fillColor: _background,
            hintText: 'Add a photo or write a message...',
            prefixIcon: IconButton(
              tooltip: 'Add photo',
              onPressed: _sending ? null : _attach,
              icon: const Icon(Icons.add_photo_alternate_outlined),
            ),
            suffixIcon: IconButton(
              tooltip: 'Send message',
              onPressed: _sending ? null : _send,
              icon: const Icon(Icons.send_outlined),
            ),
            border: const OutlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
          ),
        ),
      ],
    ),
  );
}

class _DraftPanel extends StatelessWidget {
  const _DraftPanel({required this.lessonTitle});
  final String lessonTitle;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: _lilac,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your draft',
          style: TextStyle(
            color: _ink,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          lessonTitle,
          style: const TextStyle(
            color: _ink,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'No draft yet · 20 exercises required',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 22),
        for (final name in const [
          'Choose an answer',
          'Fill in the blank',
          'Build a sentence',
          'Match the pairs',
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(name, style: const TextStyle(color: _ink)),
                ),
                const Text('0 / 5', style: TextStyle(color: _muted)),
              ],
            ),
          ),
        const SizedBox(height: 14),
        const SizedBox(
          width: double.infinity,
          child: FilledButton(onPressed: null, child: Text('Review & publish')),
        ),
        const SizedBox(height: 8),
        const Text(
          'AI replies are shown in the chat. Saving, review and publishing are not connected yet.',
          style: TextStyle(color: _muted, fontSize: 12),
        ),
      ],
    ),
  );
}
