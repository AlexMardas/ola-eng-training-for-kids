import 'package:cloud_functions/cloud_functions.dart';
import 'package:material_ui/material_ui.dart';

class StudentHomework extends StatefulWidget {
  const StudentHomework({
    super.key,
    required this.lessonId,
    this.loadHomework,
    this.sendTurn,
  });
  final String lessonId;
  final Future<Map<String, dynamic>> Function()? loadHomework;
  final Future<void> Function(String text, String requestId)? sendTurn;
  @override
  State<StudentHomework> createState() => _StudentHomeworkState();
}

class _StudentHomeworkState extends State<StudentHomework> {
  FirebaseFunctions get _functions =>
      FirebaseFunctions.instanceFor(region: 'europe-central2');
  final _message = TextEditingController();
  final _scroll = ScrollController();
  Map<String, dynamic>? _data;
  String? _error;
  bool _loading = true;
  bool _sending = false;
  String? _requestId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _message.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final Map<String, dynamic> data;
      if (widget.loadHomework != null) {
        data = await widget.loadHomework!();
      } else {
        final result = await _functions
            .httpsCallable('getStudentHomework')
            .call({'lessonId': widget.lessonId});
        data = Map<String, dynamic>.from(result.data as Map);
      }
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
        _error = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) {
          _scroll.jumpTo(_scroll.position.maxScrollExtent);
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Could not load homework. Please try again.';
        });
      }
    }
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (_sending || text.isEmpty) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    _requestId ??= DateTime.now().microsecondsSinceEpoch.toString();
    try {
      if (widget.sendTurn != null) {
        await widget.sendTurn!(text, _requestId!);
      } else {
        await _functions
            .httpsCallable(
              'studentHomeworkTurn',
              options: HttpsCallableOptions(
                timeout: const Duration(seconds: 120),
              ),
            )
            .call({
              'lessonId': widget.lessonId,
              'text': text,
              'requestId': _requestId,
            });
      }
      if (!mounted) return;
      _requestId = null;
      _message.clear();
      await _load();
    } on FirebaseFunctionsException catch (e) {
      if (mounted) {
        setState(
          () => _error =
              e.message ?? 'Could not send your answer. Please try again.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not send your answer. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_data == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error ?? 'Could not load homework.'),
            TextButton(onPressed: _load, child: const Text('Try again')),
          ],
        ),
      );
    }
    if (_data!['available'] != true) {
      return const Center(child: Text('No homework yet.'));
    }
    final messages = (_data!['messages'] as List).cast<Map<dynamic, dynamic>>();
    final done = _data!['completed'] == true;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Homework · ${_data!['topic']}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                done
                    ? 'Completed! You can keep practising.'
                    : '${_data!['index']} of ${_data!['total']} exercises completed',
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  controller: _scroll,
                  children: [
                    Text(
                      'Hi! Let’s practise ${_data!['topic']}. You can ask me for help.',
                    ),
                    const SizedBox(height: 14),
                    Text(_data!['firstQuestion'] as String),
                    for (final m in messages)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Align(
                          alignment: m['role'] == 'user'
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: m['role'] == 'user'
                                  ? const Color(0xffece8ff)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: SelectableText(m['text'] as String),
                          ),
                        ),
                      ),
                    if (_sending) const Text('Thinking…'),
                  ],
                ),
              ),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _message,
                      enabled: !_sending,
                      decoration: const InputDecoration(
                        hintText: 'Write your answer or ask for help',
                      ),
                      onChanged: (_) {
                        _requestId = null;
                      },
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton(
                    onPressed: _sending ? null : _send,
                    tooltip: 'Send',
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
