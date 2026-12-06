import 'package:cloud_functions/cloud_functions.dart';
import 'package:material_ui/material_ui.dart';

const _ink = Color(0xff253356);
const _muted = Color(0xff73809b);
const _blue = Color(0xff596ceb);
const _background = Color(0xfff6f7ff);

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final functions = FirebaseFunctions.instanceFor(region: 'europe-central2');
  late Future<List<Map<String, dynamic>>> users;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    users = functions
        .httpsCallable('listManagedUsers')
        .call()
        .then(
          (result) => (result.data['users'] as List)
              .map((u) => Map<String, dynamic>.from(u as Map))
              .toList(),
        );
  }

  Future<void> _manage([Map<String, dynamic>? user]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _ManageUserDialog(functions: functions, user: user),
    );
    if (saved == true && mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    body: SafeArea(
      child: Row(
        children: [
          Container(
            width: 215,
            color: Colors.white,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'hello, English!',
                  style: TextStyle(
                    color: _blue,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 54),
                const Text(
                  'LEARNING SPACE',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 25),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.home_outlined, color: _muted),
                  title: const Text('Home'),
                  onTap: () => Navigator.pop(context),
                ),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.people_outline, color: _blue),
                  title: Text('Users', style: TextStyle(color: _blue)),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(40, 40, 36, 48),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Users',
                                  style: TextStyle(
                                    fontSize: 30,
                                    color: _ink,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Manage access for teachers and students',
                                  style: TextStyle(color: _muted),
                                ),
                              ],
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: () => _manage(),
                            icon: const Icon(Icons.add),
                            label: const Text('Add user'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      Container(
                        padding: const EdgeInsets.all(26),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'All users',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 24),
                            FutureBuilder<List<Map<String, dynamic>>>(
                              future: users,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState !=
                                    ConnectionState.done) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                                if (snapshot.hasError) {
                                  return Column(
                                    children: [
                                      const Text('Could not load users.'),
                                      TextButton(
                                        onPressed: () => setState(_reload),
                                        child: const Text('Try again'),
                                      ),
                                    ],
                                  );
                                }
                                if (snapshot.data!.isEmpty) {
                                  return const Text('No users yet.');
                                }
                                return SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: DataTable(
                                    columns: const [
                                      DataColumn(label: Text('NAME')),
                                      DataColumn(label: Text('LOGIN')),
                                      DataColumn(label: Text('ROLE')),
                                      DataColumn(label: Text('ACCESS')),
                                      DataColumn(label: Text('ACTIONS')),
                                    ],
                                    rows: snapshot.data!
                                        .map(
                                          (user) => DataRow(
                                            cells: [
                                              DataCell(
                                                Text(
                                                  user['displayName'] as String,
                                                ),
                                              ),
                                              DataCell(
                                                Text(user['email'] as String),
                                              ),
                                              DataCell(
                                                Text(
                                                  user['role'] == 'teacher'
                                                      ? 'Teacher'
                                                      : user['role'] == 'admin'
                                                      ? 'Admin'
                                                      : 'Student',
                                                ),
                                              ),
                                              DataCell(
                                                Chip(
                                                  label: Text(
                                                    user['isActive'] == true
                                                        ? 'Active'
                                                        : 'Disabled',
                                                  ),
                                                  backgroundColor:
                                                      user['isActive'] == true
                                                      ? const Color(0xffddf5ea)
                                                      : const Color(0xffffe5e9),
                                                ),
                                              ),
                                              DataCell(
                                                TextButton(
                                                  onPressed: user['uid'] == 'pDQHLHfUCIMtAbI7X226Yatu7tI3'
                                                      ? null
                                                      : () => _manage(user),
                                                  child: const Text('Manage →'),
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                        .toList(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _ManageUserDialog extends StatefulWidget {
  const _ManageUserDialog({required this.functions, this.user});
  final FirebaseFunctions functions;
  final Map<String, dynamic>? user;
  @override
  State<_ManageUserDialog> createState() => _ManageUserDialogState();
}

class _ManageUserDialogState extends State<_ManageUserDialog> {
  final form = GlobalKey<FormState>();
  late final TextEditingController name, email, password;
  late String role;
  late bool active;
  bool busy = false;
  String? error;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.user?['displayName'] as String?);
    email = TextEditingController(text: widget.user?['email'] as String?);
    password = TextEditingController();
    role = widget.user?['role'] == 'teacher' ? 'teacher' : 'student';
    active = widget.user?['isActive'] as bool? ?? true;
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.functions.httpsCallable('manageUser').call({
        if (widget.user != null) 'uid': widget.user!['uid'],
        'displayName': name.text.trim(),
        'email': email.text.trim(),
        'role': role,
        'isActive': active,
        if (password.text.isNotEmpty) 'password': password.text,
      });
      if (mounted) Navigator.pop(context, true);
    } on FirebaseFunctionsException catch (e) {
      if (mounted) {
        setState(() => error = e.message ?? 'Could not save the user.');
      }
    } catch (_) {
      if (mounted) setState(() => error = 'Could not save the user.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.user == null ? 'Add user' : 'Manage user'),
    content: SizedBox(
      width: 420,
      child: Form(
        key: form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter a name' : null,
              ),
              TextFormField(
                controller: email,
                decoration: const InputDecoration(labelText: 'Email / login'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) =>
                    v == null ||
                        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                            .hasMatch(v.trim())
                    ? 'Enter a valid email'
                    : null,
              ),
              TextFormField(
                controller: password,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: widget.user == null
                      ? 'Password'
                      : 'New password (optional)',
                ),
                validator: (v) =>
                    (widget.user == null || (v?.isNotEmpty ?? false)) &&
                        (v?.length ?? 0) < 6
                    ? 'At least 6 characters'
                    : null,
              ),
              DropdownButtonFormField<String>(
                initialValue: role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: const [
                  DropdownMenuItem(value: 'student', child: Text('Student')),
                  DropdownMenuItem(value: 'teacher', child: Text('Teacher')),
                ],
                onChanged: busy ? null : (v) => setState(() => role = v!),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Access enabled'),
                value: active,
                onChanged: busy ? null : (v) => setState(() => active = v),
              ),
              if (error != null)
                Text(error!, style: const TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: busy ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: busy ? null : save,
        child: Text(busy ? 'Saving…' : 'Save'),
      ),
    ],
  );
}
