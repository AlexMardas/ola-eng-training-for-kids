import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:material_ui/material_ui.dart';

import 'lesson_images.dart';
import 'lesson_schedule.dart';
import 'student_homework.dart';
import 'homework_results.dart';

const _ink = Color(0xff253356);
const _muted = Color(0xff73809b);
const _blue = Color(0xff596ceb);

class LessonHistoryScreen extends StatefulWidget {
  const LessonHistoryScreen({super.key, required this.canManage});
  final bool canManage;

  @override
  State<LessonHistoryScreen> createState() => _LessonHistoryScreenState();
}

class _LessonHistoryScreenState extends State<LessonHistoryScreen> {
  late final LocalWeekController _week;

  @override
  void initState() {
    super.initState();
    _week = LocalWeekController()..addListener(_onWeekChanged);
  }

  void _onWeekChanged() => setState(() {});

  @override
  void dispose() {
    _week.removeListener(_onWeekChanged);
    _week.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Lesson history')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          key: ValueKey(_week.weekStart.millisecondsSinceEpoch),
          stream: FirebaseFirestore.instance
              .collection('lessons')
              .where(
                'scheduledAt',
                isLessThan: Timestamp.fromDate(_week.weekStart),
              )
              .orderBy('scheduledAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text('Could not load lesson history. Please try again.'),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final lessons = snapshot.data!.docs;
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text(
                  'Your past lessons, all in one place',
                  style: TextStyle(color: _muted),
                ),
                const SizedBox(height: 28),
                const Text(
                  'PAST LESSONS',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                if (lessons.isEmpty)
                  const Text(
                    'No past lessons yet.',
                    style: TextStyle(color: _muted),
                  ),
                for (final doc in lessons) ...[
                  _HistoryTile(
                    id: doc.id,
                    data: doc.data(),
                    canManage: widget.canManage,
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            );
          },
        ),
      ),
    ),
  );
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.id,
    required this.data,
    required this.canManage,
  });
  final String id;
  final Map<String, dynamic> data;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final date = (data['scheduledAt'] as Timestamp).toDate().toLocal();
    final title = data['title'] as String? ?? 'Lesson';
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        leading: CircleAvatar(
          backgroundColor: const Color(0xfffff0bf),
          child: Text(
            '${date.day}',
            style: const TextStyle(color: _ink, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(color: _ink, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}',
          style: const TextStyle(color: _muted),
        ),
        trailing: const Icon(Icons.arrow_forward, color: _blue),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PastLessonScreen(
              id: id,
              title: title,
              date: date,
              canManage: canManage,
            ),
          ),
        ),
      ),
    );
  }
}

class PastLessonScreen extends StatelessWidget {
  const PastLessonScreen({
    super.key,
    required this.id,
    required this.title,
    required this.date,
    this.canManage = false,
  });
  final String id;
  final String title;
  final DateTime date;
  final bool canManage;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Past lesson')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}',
              style: const TextStyle(color: _muted),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xfffff0bf),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'LESSON TOPIC',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Your lesson materials',
              style: TextStyle(
                color: _ink,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xffece8ff),
                  child: Icon(Icons.image_outlined, color: _blue),
                ),
                title: const Text('Lesson materials'),
                subtitle: const Text('Photos shared by your teacher'),
                trailing: const Icon(Icons.arrow_forward, color: _blue),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LessonImagesScreen(
                      lessonId: id,
                      title: title,
                      isTeacher: false,
                      archived: true,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xffddf5ea),
                  child: Icon(Icons.assignment_outlined, color: _blue),
                ),
                title: Text(canManage ? 'Students’ homework' : 'Past homework'),
                subtitle: Text(
                  canManage ? 'View homework by student' : 'Open your homework',
                ),
                trailing: const Icon(Icons.arrow_forward, color: _blue),
                onTap: canManage
                    ? () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              PastLessonStudentsScreen(lessonId: id),
                        ),
                      )
                    : () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => Scaffold(
                            appBar: AppBar(title: const Text('Homework')),
                            body: SafeArea(
                              child: StudentHomework(lessonId: id),
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class PastLessonStudentsScreen extends StatefulWidget {
  const PastLessonStudentsScreen({super.key, required this.lessonId});
  final String lessonId;
  @override
  State<PastLessonStudentsScreen> createState() =>
      _PastLessonStudentsScreenState();
}

class _PastLessonStudentsScreenState extends State<PastLessonStudentsScreen> {
  late Future<HttpsCallableResult<dynamic>> _students;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _students = FirebaseFunctions.instanceFor(region: 'europe-central2')
        .httpsCallable('listLessonHistoryStudents')
        .call({'lessonId': widget.lessonId});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Students’ homework')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: FutureBuilder<HttpsCallableResult<dynamic>>(
          future: _students,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Could not load students.'),
                    TextButton(
                      onPressed: () => setState(_load),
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
                final name = students[index]['displayName'] as String;
                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xffece8ff),
                      child: Icon(Icons.person_outline, color: _blue),
                    ),
                    title: Text(name),
                    trailing: const Icon(Icons.arrow_forward, color: _blue),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => StudentHomeworkResultScreen(
                          name: name,
                          studentId: students[index]['uid'] as String,
                          lessonId: widget.lessonId,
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
