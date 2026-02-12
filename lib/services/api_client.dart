import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:out_ai_dea/config/api_config.dart';
import 'package:out_ai_dea/models/app_models.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class LoginResult {
  final String token;
  final String? tokenType;

  const LoginResult({required this.token, this.tokenType});
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final base = Uri.parse(ApiConfig.baseUrl);
    final prefix = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    final fullPath = '$prefix$path';
    return Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: fullPath,
      queryParameters: query?.map((key, value) => MapEntry(key, '$value')),
    );
  }

  Map<String, String> _headers({bool json = false}) {
    return {
      if (json) 'Content-Type': 'application/json',
      if (_token != null && _token!.isNotEmpty)
        'Authorization': 'Bearer $_token',
    };
  }

  dynamic _decode(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(res.statusCode, res.body);
    }
    if (res.body.isEmpty) return null;
    return jsonDecode(res.body);
  }

  Future<LoginResult> login(String email, String password) async {
    final res = await _client.post(
      _uri('/auth/login'),
      headers: _headers(json: true),
      body: jsonEncode({'email': email, 'password': password}),
    );
    final body = _decode(res);
    if (body is! Map<String, dynamic>) {
      throw const ApiException(500, 'Invalid login response');
    }
    final token = (body['access_token'] ?? body['token'] ?? body['jwt'] ?? '')
        .toString();
    if (token.isEmpty) {
      throw const ApiException(500, 'Token not found in login response');
    }
    return LoginResult(token: token, tokenType: body['token_type']?.toString());
  }

  Future<void> signup(String email, String password) async {
    final res = await _client.post(
      _uri('/auth/signup'),
      headers: _headers(json: true),
      body: jsonEncode({'email': email, 'password': password}),
    );
    _decode(res);
  }

  Future<List<Semester>> getSemesters() async {
    final res = await _client.get(_uri('/semesters/'), headers: _headers());
    final body = _decode(res);
    if (body is! List) return const [];
    return body.whereType<Map<String, dynamic>>().map((e) {
      final year = (e['year'] ?? 0) as int;
      final term = (e['term'] ?? '').toString();
      return Semester(
        id: '${e['id']}',
        year: year,
        term: term,
        name: '$year-$term',
      );
    }).toList();
  }

  Future<Semester> createSemester({
    required int year,
    required String term,
  }) async {
    final res = await _client.post(
      _uri('/semesters/'),
      headers: _headers(json: true),
      body: jsonEncode({'year': year, 'term': term}),
    );
    final body = _decode(res) as Map<String, dynamic>;
    return Semester(
      id: '${body['id']}',
      year: (body['year'] ?? 0) as int,
      term: (body['term'] ?? '').toString(),
      name: '${body['year']}-${body['term']}',
    );
  }

  Future<List<Subject>> getCoursesBySemester(String semesterId) async {
    final res = await _client.get(
      _uri('/semesters/$semesterId/courses'),
      headers: _headers(),
    );
    final body = _decode(res);
    if (body is! List) return const [];
    return body.whereType<Map<String, dynamic>>().map((e) {
      return Subject(
        id: '${e['id']}',
        name: (e['name'] ?? '').toString(),
        semesterId: '${e['semester_id']}',
        professor: e['professor']?.toString(),
      );
    }).toList();
  }

  Future<Subject> createCourse({
    required String name,
    required String semesterId,
    String? professor,
  }) async {
    final res = await _client.post(
      _uri('/courses/'),
      headers: _headers(json: true),
      body: jsonEncode({
        'name': name,
        'semester_id': int.parse(semesterId),
        if (professor != null && professor.isNotEmpty) 'professor': professor,
      }),
    );
    final body = _decode(res) as Map<String, dynamic>;
    return Subject(
      id: '${body['id']}',
      name: (body['name'] ?? '').toString(),
      semesterId: '${body['semester_id']}',
      professor: body['professor']?.toString(),
    );
  }

  Future<List<PdfFile>> uploadMaterials({
    required String courseId,
    required List<PlatformFile> files,
  }) async {
    final req = http.MultipartRequest(
      'POST',
      _uri('/materials/upload', {'course_id': courseId}),
    );
    req.headers.addAll(_headers());
    for (final f in files) {
      if (f.bytes != null) {
        req.files.add(
          http.MultipartFile.fromBytes('files', f.bytes!, filename: f.name),
        );
      } else if (f.path != null) {
        req.files.add(
          await http.MultipartFile.fromPath('files', f.path!, filename: f.name),
        );
      }
    }

    final streamRes = await _client.send(req);
    final res = await http.Response.fromStream(streamRes);
    final body = _decode(res);
    if (body is! List) return const [];
    return body.whereType<Map<String, dynamic>>().map((e) {
      return PdfFile(
        id: '${e['id']}',
        name: (e['file_name'] ?? '').toString(),
        date: (e['created_at'] ?? '').toString().split('T').first,
        subjectId: '${e['course_id']}',
        s3Key: e['s3_key']?.toString(),
      );
    }).toList();
  }

  Future<Summary> generateSummary({
    required String courseId,
    required List<String> materialIds,
  }) async {
    final res = await _client.post(
      _uri('/summaries/generate', {'course_id': courseId}),
      headers: _headers(json: true),
      body: jsonEncode(materialIds.map(int.parse).toList()),
    );
    final body = _decode(res) as Map<String, dynamic>;
    return _summaryFromJson(body, fallbackCourseId: courseId);
  }

  Future<Summary> getSummaryHub(String summaryId) async {
    final res = await _client.get(
      _uri('/summaries/$summaryId/hub'),
      headers: _headers(),
    );
    final body = _decode(res) as Map<String, dynamic>;
    final summaryInfo =
        (body['summary_info'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final merged = <String, dynamic>{
      ...summaryInfo,
      'chat_histories': body['chat_histories'] ?? const [],
      'keywords': body['keywords'] ?? const [],
      'references': body['references'] ?? const [],
    };
    return _summaryFromJson(
      merged,
      fallbackCourseId: '${summaryInfo['course_id'] ?? ''}',
    );
  }

  Future<ChatItem> chatWithSummary({
    required String summaryId,
    required String question,
  }) async {
    final res = await _client.post(
      _uri('/summaries/$summaryId/chat'),
      headers: _headers(json: true),
      body: jsonEncode({'question': question}),
    );
    final body = _decode(res) as Map<String, dynamic>;
    return ChatItem(
      id: '${body['id']}',
      question: (body['question'] ?? '').toString(),
      answer: (body['answer'] ?? '').toString(),
      sourceLocation: body['source_location']?.toString(),
      createdAt:
          DateTime.tryParse(body['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Future<List<KeywordItem>> extractKeywords(String summaryId) async {
    final res = await _client.post(
      _uri('/summaries/$summaryId/keywords'),
      headers: _headers(),
    );
    final body = _decode(res);
    if (body is! List) return const [];
    return body.whereType<Map<String, dynamic>>().map((e) {
      return KeywordItem(
        id: '${e['id']}',
        word: (e['word'] ?? '').toString(),
        externalLink: e['external_link']?.toString(),
      );
    }).toList();
  }

  Future<SummaryBlock> editSummaryBlock({
    required String blockId,
    required String content,
  }) async {
    final res = await _client.patch(
      _uri('/blocks/$blockId', {'content': content}),
      headers: _headers(),
    );
    final body = _decode(res) as Map<String, dynamic>;
    return SummaryBlock(
      id: '${body['id']}',
      koreanContent: (body['korean_content'] ?? '').toString(),
      translatedContent: body['translated_content']?.toString(),
      sequence: (body['sequence'] ?? 0) as int,
    );
  }

  Future<SummaryBlock> translateSummaryBlock(String blockId) async {
    final res = await _client.patch(
      _uri('/blocks/$blockId/translate'),
      headers: _headers(),
    );
    final body = _decode(res) as Map<String, dynamic>;
    return SummaryBlock(
      id: '${body['id']}',
      koreanContent: (body['korean_content'] ?? '').toString(),
      translatedContent: body['translated_content']?.toString(),
      sequence: (body['sequence'] ?? 0) as int,
    );
  }

  Summary _summaryFromJson(
    Map<String, dynamic> body, {
    required String fallbackCourseId,
  }) {
    final materials =
        (body['materials'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .toList() ??
        const [];
    final blocks =
        (body['blocks'] as List?)?.whereType<Map<String, dynamic>>().toList() ??
        const [];
    final chatHistories =
        (body['chat_histories'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .toList() ??
        const [];
    final keywords =
        (body['keywords'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .toList() ??
        const [];
    final references =
        (body['references'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .toList() ??
        const [];

    final sortedBlocks = [...blocks]
      ..sort(
        (a, b) => ((a['sequence'] ?? 0) as int).compareTo(
          (b['sequence'] ?? 0) as int,
        ),
      );

    final markdown = sortedBlocks
        .map((b) => (b['korean_content'] ?? '').toString().trim())
        .where((e) => e.isNotEmpty)
        .join('\n\n');

    return Summary(
      id: '${body['id']}',
      title: (body['title'] ?? '요약본').toString(),
      date: (body['created_at'] ?? '').toString().split('T').first,
      subjectId: '${body['course_id'] ?? fallbackCourseId}',
      sourceFileIds: materials.map((m) => '${m['id']}').toList(),
      content: markdown,
      blocks: sortedBlocks
          .map(
            (e) => SummaryBlock(
              id: '${e['id']}',
              koreanContent: (e['korean_content'] ?? '').toString(),
              translatedContent: e['translated_content']?.toString(),
              sequence: (e['sequence'] ?? 0) as int,
            ),
          )
          .toList(),
      keywords: keywords
          .map(
            (e) => KeywordItem(
              id: '${e['id']}',
              word: (e['word'] ?? '').toString(),
              externalLink: e['external_link']?.toString(),
            ),
          )
          .toList(),
      references: references
          .map(
            (e) => ReferenceItem(
              id: '${e['id']}',
              title: (e['title'] ?? '').toString(),
              linkUrl: (e['link_url'] ?? '').toString(),
            ),
          )
          .toList(),
      chats: chatHistories
          .map(
            (e) => ChatItem(
              id: '${e['id']}',
              question: (e['question'] ?? '').toString(),
              answer: (e['answer'] ?? '').toString(),
              sourceLocation: e['source_location']?.toString(),
              createdAt:
                  DateTime.tryParse(e['created_at']?.toString() ?? '') ??
                  DateTime.now(),
            ),
          )
          .toList(),
    );
  }
}
