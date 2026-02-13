import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:out_ai_dea/models/app_models.dart';
import 'package:out_ai_dea/providers/auth_provider.dart';

final semestersProvider = StateNotifierProvider<SemestersNotifier, List<Semester>>(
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

final subjectsNotifierProvider = StateNotifierProvider<SubjectsNotifier, List<Subject>>(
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

  bool isSemesterLoaded(String semesterId) => _loadedSemesterIds.contains(semesterId);
}

final subjectsProvider = Provider.family<List<Subject>, String>((ref, semesterId) {
  final all = ref.watch(subjectsNotifierProvider);
  return all.where((s) => s.semesterId == semesterId).toList();
});

final pdfFilesProvider = StateNotifierProvider.family<PdfFilesNotifier, List<PdfFile>, String>(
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
    final created = await api.uploadMaterials(courseId: subjectId, files: files);
    state = [...state, ...created];
  }
}

final summariesProvider = StateNotifierProvider.family<SummariesNotifier, List<Summary>, String>(
  (ref, subjectId) => SummariesNotifier(ref, subjectId),
);

class SummariesNotifier extends StateNotifier<List<Summary>> {
  SummariesNotifier(this._ref, this.subjectId) : super(const []);

  final Ref _ref;
  final String subjectId;

  Future<Summary?> generateSummary(List<String> selectedPdfIds) async {
    final api = _ref.read(apiClientProvider);
    final created = await api.generateSummary(
      courseId: subjectId,
      materialIds: selectedPdfIds,
    );
    state = [created, ...state];
    return created;
  }

  Future<void> hydrateSummaryHub(String summaryId) async {
    final api = _ref.read(apiClientProvider);
    final loaded = await api.getSummaryHub(summaryId);
    state = [
      for (final s in state)
        if (s.id == summaryId) loaded else s,
    ];
  }
}

final usedPdfIdsProvider = Provider.family<Set<String>, String>((ref, subjectId) {
  final summaries = ref.watch(summariesProvider(subjectId));
  final ids = <String>{};
  for (final s in summaries) {
    ids.addAll(s.sourceFileIds);
  }
  return ids;
});
