class Semester {
  final String id;
  final String name;
  final int year;
  final String term;

  const Semester({
    required this.id,
    required this.name,
    required this.year,
    required this.term,
  });
}

class Subject {
  final String id;
  final String name;
  final String semesterId;
  final String colorHex;
  final String? professor;

  const Subject({
    required this.id,
    required this.name,
    required this.semesterId,
    this.colorHex = '0xFF0E4A84',
    this.professor,
  });
}

class PdfFile {
  final String id;
  final String name;
  final String date;
  final String subjectId;
  final String? s3Key;
  final String assetPath;

  const PdfFile({
    required this.id,
    required this.name,
    required this.date,
    required this.subjectId,
    this.s3Key,
    this.assetPath = 'assets/Lean.pdf',
  });
}

class Summary {
  final String id;
  final String title;
  final String date;
  final String subjectId;
  final List<String> sourceFileIds;
  final String content;
  final List<SummaryBlock> blocks;
  final List<KeywordItem> keywords;
  final List<ReferenceItem> references;
  final List<ChatItem> chats;

  const Summary({
    required this.id,
    required this.title,
    required this.date,
    required this.subjectId,
    required this.sourceFileIds,
    this.content = '',
    this.blocks = const [],
    this.keywords = const [],
    this.references = const [],
    this.chats = const [],
  });
}

class SummaryBlock {
  final String id;
  final String koreanContent;
  final String? translatedContent;
  final int sequence;

  const SummaryBlock({
    required this.id,
    required this.koreanContent,
    required this.sequence,
    this.translatedContent,
  });
}

class KeywordItem {
  final String id;
  final String word;
  final String? externalLink;

  const KeywordItem({
    required this.id,
    required this.word,
    this.externalLink,
  });
}

class ReferenceItem {
  final String id;
  final String title;
  final String linkUrl;

  const ReferenceItem({
    required this.id,
    required this.title,
    required this.linkUrl,
  });
}

class ChatItem {
  final String id;
  final String question;
  final String answer;
  final String? sourceLocation;
  final DateTime createdAt;

  const ChatItem({
    required this.id,
    required this.question,
    required this.answer,
    required this.createdAt,
    this.sourceLocation,
  });
}
