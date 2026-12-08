import 'package:cloud_functions/cloud_functions.dart';
import 'package:material_ui/material_ui.dart';

const _ink = Color(0xff253356);
const _muted = Color(0xff73809b);
final _functions = FirebaseFunctions.instanceFor(region: 'europe-central2');

class HomeworkResultsScreen extends StatefulWidget {
  const HomeworkResultsScreen({super.key});
  @override
  State<HomeworkResultsScreen> createState() => _HomeworkResultsScreenState();
}

class _HomeworkResultsScreenState extends State<HomeworkResultsScreen> {
  late Future<HttpsCallableResult<dynamic>> _load;
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    _load = _functions.httpsCallable('listHomeworkResults').call();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Results')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: FutureBuilder(
          future: _load,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Could not load results.'),
                    TextButton(
                      onPressed: () => setState(_refresh),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final students =
                (snapshot.data!.data['students'] as List)
                    .cast<Map<dynamic, dynamic>>()
                    .toList()
                  ..sort(
                    (a, b) => (a['displayName'] as String)
                        .toLowerCase()
                        .compareTo((b['displayName'] as String).toLowerCase()),
                  );
            if (students.isEmpty) {
              return const Center(child: Text('No students yet.'));
            }
            return ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: students.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final student = students[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.person_outline),
                    ),
                    title: Text(student['displayName'] as String),
                    subtitle: Text(
                      student['hasReport'] == true
                          ? 'Completed homework available'
                          : 'No completed homework yet',
                    ),
                    trailing: const Icon(Icons.arrow_forward),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => StudentHomeworkResultScreen(
                          studentId: student['uid'] as String,
                          name: student['displayName'] as String,
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    ),
  );
}

class StudentHomeworkResultScreen extends StatelessWidget {
  const StudentHomeworkResultScreen({
    super.key,
    required this.studentId,
    required this.name,
    this.lessonId,
    this.loadResult,
  });
  final String studentId;
  final String name;
  final String? lessonId;
  final Future<Map<String, dynamic>> Function()? loadResult;

  Future<Map<String, dynamic>> _load() async {
    if (loadResult != null) return loadResult!();
    final result = await _functions.httpsCallable('getHomeworkResult').call({
      'studentId': studentId,
      if (lessonId != null) 'lessonId': lessonId,
    });
    return Map<String, dynamic>.from(result.data as Map);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(name)),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: FutureBuilder(
          future: _load(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Could not load the report.'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final data = snapshot.data!;
            if (data['available'] != true) {
              return const Center(child: Text('No completed homework yet.'));
            }
            final attempts = (data['attempts'] as List)
                .cast<Map<dynamic, dynamic>>();
            final total = data['total'] as int;
            final completedAt = data['completedAt'] as int?;
            final strong = <String>[];
            final needsPractice = <String>[];
            for (var i = 0; i < total; i++) {
              final events = attempts
                  .where((event) => event['exerciseIndex'] == i)
                  .toList();
              if (events.isEmpty) continue;
              final hadDifficulty = events.any(
                (event) =>
                    event['usedHint'] == true ||
                    (event['isAttempt'] == true && event['isCorrect'] != true),
              );
              final label = 'Exercise ${i + 1}: ${events.first['focus']}';
              (hadDifficulty ? needsPractice : strong).add(label);
            }
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  data['topic'] as String,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Completed · $total exercises${completedAt == null ? '' : ' · ${_date(DateTime.fromMillisecondsSinceEpoch(completedAt).toLocal())}'}',
                  style: const TextStyle(color: _muted),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Went well',
                  style: TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  strong.isEmpty
                      ? 'No exercises completed without mistakes or hints.'
                      : strong.join('\n'),
                  style: const TextStyle(color: _muted),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Needed more practice',
                  style: TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  needsPractice.isEmpty
                      ? 'No difficulties recorded.'
                      : needsPractice.join('\n'),
                  style: const TextStyle(color: _muted),
                ),
                const SizedBox(height: 24),
                for (var i = 0; i < total; i++) _exerciseReport(i, attempts),
              ],
            );
          },
        ),
      ),
    ),
  );

  static String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  Widget _exerciseReport(int index, List<Map<dynamic, dynamic>> all) {
    final events = all.where((e) => e['exerciseIndex'] == index).toList();
    if (events.isEmpty) return const SizedBox.shrink();
    final wrong = events
        .where((e) => e['isAttempt'] == true && e['isCorrect'] != true)
        .length;
    final hints = events.where((e) => e['usedHint'] == true).length;
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Exercise ${index + 1} · ${events.first['focus']}',
              style: const TextStyle(color: _ink, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(events.first['question'] as String),
            const SizedBox(height: 8),
            Text(
              wrong == 0
                  ? 'Correct without recorded mistakes'
                  : 'Corrected after $wrong incorrect ${wrong == 1 ? 'attempt' : 'attempts'}',
              style: const TextStyle(color: _muted),
            ),
            if (hints > 0)
              Text(
                'Hints requested: $hints',
                style: const TextStyle(color: _muted),
              ),
            for (final event in events) ...[
              const SizedBox(height: 10),
              Text('Student: ${event['response']}'),
              if ((event['reply'] as String? ?? '').isNotEmpty)
                Text('Tutor: ${event['reply']}'),
              if ((event['observation'] as String? ?? '').isNotEmpty)
                Text(
                  'AI note: ${event['observation']}',
                  style: const TextStyle(color: _muted),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
