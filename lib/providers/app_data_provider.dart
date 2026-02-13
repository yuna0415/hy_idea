import 'dart:developer' as developer;

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:out_ai_dea/models/app_models.dart';
import 'package:out_ai_dea/providers/auth_provider.dart';
import 'package:out_ai_dea/services/api_client.dart';

final semestersProvider =
    StateNotifierProvider<SemestersNotifier, List<Semester>>(
      (ref) => SemestersNotifier(ref),
    );

class SemestersNotifier extends StateNotifier<List<Semester>> {
  SemestersNotifier(this._ref) : super(const []);

  final Ref _ref;

  Future<void> fetchSemesters() async {
    final api = _ref.read(apiClientProvider);
    final list = await api.getSemesters();
    state = list;

    final selected = _ref.read(selectedSemesterProvider);
    if (selected == null && list.isNotEmpty) {
      _ref.read(selectedSemesterProvider.notifier).state = list.first;
    }
  }

  Future<Semester?> createSemester({
    required int year,
    required String term,
  }) async {
    final api = _ref.read(apiClientProvider);
    final created = await api.createSemester(year: year, term: term);
    state = [...state, created];
    return created;
  }
}

final selectedSemesterProvider = StateProvider<Semester?>((ref) => null);

final subjectsNotifierProvider =
    StateNotifierProvider<SubjectsNotifier, List<Subject>>(
      (ref) => SubjectsNotifier(ref),
    );

class SubjectsNotifier extends StateNotifier<List<Subject>> {
  SubjectsNotifier(this._ref) : super(const []);

  final Ref _ref;
  final Set<String> _loadedSemesterIds = {};

  Future<void> fetchBySemester(String semesterId) async {
    final api = _ref.read(apiClientProvider);
    final fetched = await api.getCoursesBySemester(semesterId);
    final preserved = state.where((s) => s.semesterId != semesterId).toList();
    state = [...preserved, ...fetched];
    _loadedSemesterIds.add(semesterId);
  }

  Future<Subject?> addSubject({
    required String name,
    required String semesterId,
    String? professor,
  }) async {
    final api = _ref.read(apiClientProvider);
    final created = await api.createCourse(
      name: name,
      semesterId: semesterId,
      professor: professor,
    );
    state = [...state, created];
    _loadedSemesterIds.add(semesterId);
    return created;
  }

  bool isSemesterLoaded(String semesterId) =>
      _loadedSemesterIds.contains(semesterId);
}

final subjectsProvider = Provider.family<List<Subject>, String>((
  ref,
  semesterId,
) {
  final all = ref.watch(subjectsNotifierProvider);
  return all.where((s) => s.semesterId == semesterId).toList();
});

final pdfFilesProvider =
    StateNotifierProvider.family<PdfFilesNotifier, List<PdfFile>, String>(
      (ref, subjectId) => PdfFilesNotifier(ref, subjectId),
    );

class PdfFilesNotifier extends StateNotifier<List<PdfFile>> {
  PdfFilesNotifier(this._ref, this.subjectId) : super(const []);

  final Ref _ref;
  final String subjectId;
  bool _isLoaded = false;

  Future<void> fetchIfNeeded() async {
    if (_isLoaded) return;
    final api = _ref.read(apiClientProvider);
    final fetched = await api.getCourseMaterials(subjectId);
    state = fetched;
    _isLoaded = true;
  }

  Future<void> uploadFiles(List<PlatformFile> files) async {
    final api = _ref.read(apiClientProvider);
    final created = await api.uploadMaterials(
      courseId: subjectId,
      files: files,
    );
    state = [...state, ...created];
  }
}

final summariesProvider =
    StateNotifierProvider.family<SummariesNotifier, List<Summary>, String>(
      (ref, subjectId) => SummariesNotifier(ref, subjectId),
    );

class SummariesNotifier extends StateNotifier<List<Summary>> {
  SummariesNotifier(this._ref, this.subjectId) : super(const []);

  final Ref _ref;
  final String subjectId;
  bool _isLoaded = false;

  Future<void> fetchIfNeeded() async {
    if (_isLoaded) return;
    final api = _ref.read(apiClientProvider);
    final fetched = await api.getSummariesByCourse(subjectId);
    final hydrated = await Future.wait(
      fetched.map((s) => _hydrateSingle(api, s)),
    );
    state = _uniquifyTitles(hydrated);
    _isLoaded = true;
  }

  Future<Summary?> generateSummary(List<String> selectedPdfIds) async {
    final api = _ref.read(apiClientProvider);
    print(
      '[SummariesNotifier.generateSummary] subjectId=$subjectId selectedPdfIds=$selectedPdfIds',
    );
    final created = await api.generateSummary(
      courseId: subjectId,
      materialIds: selectedPdfIds,
    );
    final hydrated = await _hydrateSingle(api, created);
    state = _uniquifyTitles([hydrated, ...state]);
    return hydrated;
  }

  Future<void> hydrateSummaryHub(String summaryId) async {
    final api = _ref.read(apiClientProvider);
    final loaded = await api.getSummaryHub(summaryId);
    state = _uniquifyTitles([
      for (final s in state)
        if (s.id == summaryId) loaded else s,
    ]);
  }

  Future<Summary> _hydrateSingle(ApiClient api, Summary summary) async {
    if (summary.id.isEmpty || summary.id == 'null') return summary;
    try {
      return await api.getSummaryDetail(summary.id);
    } catch (_) {
      try {
        return await api.getSummaryHub(summary.id);
      } catch (_) {
        return summary;
      }
    }
  }

  List<Summary> _uniquifyTitles(List<Summary> list) {
    final counts = <String, int>{};
    final seenIds = <String>{};
    final result = <Summary>[];
    for (final s in list) {
      final id = s.id.trim();
      if (id.isNotEmpty && seenIds.contains(id)) {
        continue;
      }
      if (id.isNotEmpty) {
        seenIds.add(id);
      }
      final base = s.title.trim().isEmpty ? '요약 내용 없음' : s.title.trim();
      final next = (counts[base] ?? 0) + 1;
      counts[base] = next;
      final uniqueTitle = '$base $next';
      result.add(
        Summary(
          id: s.id,
          title: uniqueTitle,
          date: s.date,
          subjectId: s.subjectId,
          sourceFileIds: s.sourceFileIds,
          content: s.content,
          blocks: s.blocks,
          keywords: s.keywords,
          references: s.references,
          chats: s.chats,
        ),
      );
    }
    return result;
  }
}

final usedPdfIdsProvider = Provider.family<Set<String>, String>((
  ref,
  subjectId,
) {
  final summaries = ref.watch(summariesProvider(subjectId));
  final ids = <String>{};
  for (final s in summaries) {
    ids.addAll(s.sourceFileIds);
  }
  return ids;
});
