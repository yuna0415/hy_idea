import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:out_ai_dea/colors.dart';
import 'package:out_ai_dea/models/app_models.dart';
import 'package:out_ai_dea/providers/app_data_provider.dart';
import 'package:out_ai_dea/providers/auth_provider.dart';
import 'package:out_ai_dea/screens/subject_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _loadingSemesters = false;
  bool _loadingSubjects = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitial());
  }

  Future<void> _loadInitial() async {
    final auth = ref.read(authProvider);
    if (!auth.isLoggedIn) return;
    await _loadSemesters();
    await _loadSubjectsForSelectedSemester();
  }

  Future<void> _loadSemesters() async {
    setState(() => _loadingSemesters = true);
    try {
      await ref.read(semestersProvider.notifier).fetchSemesters();
    } finally {
      if (mounted) setState(() => _loadingSemesters = false);
    }
  }

  Future<void> _loadSubjectsForSelectedSemester() async {
    final selectedSemester = ref.read(selectedSemesterProvider);
    if (selectedSemester == null) return;
    setState(() => _loadingSubjects = true);
    try {
      await ref
          .read(subjectsNotifierProvider.notifier)
          .fetchBySemester(selectedSemester.id);
    } finally {
      if (mounted) setState(() => _loadingSubjects = false);
    }
  }

  Future<void> _onAvatarTap() async {
    final auth = ref.read(authProvider);
    if (auth.isLoggedIn) {
      ref.read(authProvider.notifier).logout();
      ref.read(selectedSemesterProvider.notifier).state = null;
      return;
    }
    await _showAuthDialog();
    if (!mounted) return;
    final updated = ref.read(authProvider);
    if (updated.isLoggedIn) {
      await _loadInitial();
    } else if (updated.error != null) {
      _showError(updated.error!);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showAuthDialog() async {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    bool isSignup = false;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocalState) {
            final auth = ref.watch(authProvider);
            return AlertDialog(
              title: Text(isSignup ? '회원가입' : '로그인'),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: passwordController,
                      decoration: const InputDecoration(labelText: 'Password'),
                      obscureText: true,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () =>
                              setLocalState(() => isSignup = !isSignup),
                          child: Text(isSignup ? '로그인으로' : '회원가입으로'),
                        ),
                      ],
                    ),
                    if (auth.error != null)
                      Text(
                        auth.error!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('취소'),
                ),
                FilledButton(
                  onPressed: auth.isLoading
                      ? null
                      : () async {
                          final email = emailController.text.trim();
                          final pw = passwordController.text;
                          if (email.isEmpty || pw.isEmpty) return;

                          if (isSignup) {
                            final ok = await ref
                                .read(authProvider.notifier)
                                .signup(email: email, password: pw);
                            if (ok && mounted) {
                              _showError('회원가입 완료. 로그인해주세요.');
                              setLocalState(() => isSignup = false);
                            }
                            return;
                          }
                          final ok = await ref
                              .read(authProvider.notifier)
                              .login(email: email, password: pw);
                          if (ok && ctx.mounted) {
                            Navigator.pop(ctx);
                          }
                        },
                  child: Text(isSignup ? '가입' : '로그인'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final selectedSemester = ref.watch(selectedSemesterProvider);
    final subjects = selectedSemester != null
        ? ref.watch(subjectsProvider(selectedSemester.id))
        : <Subject>[];

    final isBusy = _loadingSemesters || _loadingSubjects || auth.isLoading;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: HanyangColor.blue,
        title: const Text(
          'HY-Rchive',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          if (isBusy)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: _onAvatarTap,
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                child: auth.isLoggedIn
                    ? Text(
                        auth.displayId,
                        style: TextStyle(
                          color: HanyangColor.blue,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      )
                    : const Icon(
                        Icons.person_outline,
                        color: HanyangColor.blue,
                      ),
              ),
            ),
          ),
        ],
      ),
      drawer: _HomeDrawer(onSemesterChanged: _loadSubjectsForSelectedSemester),
      body: Row(
        children: [
          Expanded(
            child: auth.isLoggedIn
                ? _SubjectGrid(subjects: subjects)
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.folder_open,
                          size: 80,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '로그인 후 과목을 확인하세요',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _HomeDrawer extends ConsumerWidget {
  const _HomeDrawer({required this.onSemesterChanged});

  final Future<void> Function() onSemesterChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semesters = ref.watch(semestersProvider);
    final selected = ref.watch(selectedSemesterProvider);

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 8, 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      '학기 선택',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '학기 추가',
                    onPressed: () => _showAddSemesterDialog(context, ref),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
            ...semesters.map(
              (s) => ListTile(
                leading: Icon(
                  Icons.calendar_month,
                  color: selected?.id == s.id ? HanyangColor.blue : Colors.grey,
                ),
                title: Text(
                  s.name,
                  style: TextStyle(
                    fontWeight: selected?.id == s.id
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                onTap: () async {
                  ref.read(selectedSemesterProvider.notifier).state = s;
                  Navigator.pop(context);
                  await onSemesterChanged();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddSemesterDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final yearController = TextEditingController(
      text: '${DateTime.now().year}',
    );
    String selectedTerm = '1';
    bool submitting = false;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocalState) {
            return AlertDialog(
              title: const Text('학기 추가'),
              content: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: yearController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '연도 (예: 2026)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedTerm,
                      decoration: const InputDecoration(labelText: '학기'),
                      items: const [
                        DropdownMenuItem(value: '1', child: Text('1학기')),
                        DropdownMenuItem(value: '2', child: Text('2학기')),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        setLocalState(() => selectedTerm = v);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('취소'),
                ),
                FilledButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          final year = int.tryParse(yearController.text.trim());
                          if (year == null) return;
                          setLocalState(() => submitting = true);
                          try {
                            final created = await ref
                                .read(semestersProvider.notifier)
                                .createSemester(year: year, term: selectedTerm);
                            if (created != null) {
                              ref
                                      .read(selectedSemesterProvider.notifier)
                                      .state =
                                  created;
                              await onSemesterChanged();
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                          } catch (e) {
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text('학기 추가 실패: $e')),
                              );
                            }
                          } finally {
                            if (ctx.mounted)
                              setLocalState(() => submitting = false);
                          }
                        },
                  child: submitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('추가'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _SubjectGrid extends StatelessWidget {
  final List<Subject> subjects;

  const _SubjectGrid({required this.subjects});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 1.2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
        ),
        itemCount: subjects.length + 1,
        itemBuilder: (context, index) {
          if (index == subjects.length) return const _AddSubjectCard();
          return _SubjectCard(subject: subjects[index]);
        },
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final Subject subject;

  const _SubjectCard({required this.subject});

  @override
  Widget build(BuildContext context) {
    final color = Color(int.parse(subject.colorHex));
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SubjectPage(subject: subject)),
      ),
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                subject.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddSubjectCard extends ConsumerWidget {
  const _AddSubjectCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => _showAddSubjectDialog(context, ref),
      child: Card(
        color: Colors.grey.shade100,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: Colors.grey.shade300,
            style: BorderStyle.solid,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_circle_outline, size: 48, color: Colors.grey),
              SizedBox(height: 8),
              Text(
                '과목 추가',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddSubjectDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final professorController = TextEditingController();
    final selectedSemester = ref.read(selectedSemesterProvider);
    if (selectedSemester == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('과목 추가'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(hintText: '과목 이름'),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: professorController,
              decoration: const InputDecoration(hintText: '교수명(선택)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;
              await ref
                  .read(subjectsNotifierProvider.notifier)
                  .addSubject(
                    name: name,
                    semesterId: selectedSemester.id,
                    professor: professorController.text.trim().isEmpty
                        ? null
                        : professorController.text.trim(),
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('추가'),
          ),
        ],
      ),
    );
  }
}
