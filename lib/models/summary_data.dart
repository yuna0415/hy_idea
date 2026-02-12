/// 정리본 ID별 본문, 번역, 키워드 데이터
class SummaryContentData {
  final String content; // 마크다운 형식
  final Map<String, dynamic> translatedData;
  final List<String> keywords;
  final String aiDefaultAnswer; // AI 봇 기본 답변 (해당 정리본 주제 기반)

  const SummaryContentData({
    required this.content,
    required this.translatedData,
    required this.keywords,
    this.aiDefaultAnswer = '해당 정리본 내용을 기반으로 한 답변입니다.',
  });

  static String getContent(String summaryId) {
    return _data[summaryId]?.content ?? _defaultContent(summaryId);
  }

  static Map<String, dynamic> getTranslatedData(String summaryId) {
    return _data[summaryId]?.translatedData ?? _defaultTranslatedData(summaryId);
  }

  static List<String> getKeywords(String summaryId) {
    return _data[summaryId]?.keywords ?? [];
  }

  static String getAiAnswer(String summaryId) {
    return _data[summaryId]?.aiDefaultAnswer ?? '해당 정리본 내용을 기반으로 한 답변입니다.';
  }

  static String convertToMarkdown(Map<String, dynamic> data) {
    final sb = StringBuffer();
    sb.writeln("# ${data['title']}");
    if (data.containsKey('sections')) {
      for (var section in data['sections']) {
        sb.writeln("\n## ${section['heading']}");
        for (var item in section['items']) {
          sb.writeln("\n* ${item['en']}");
          sb.writeln("  ${item['ko']}");
        }
      }
    }
    return sb.toString();
  }

  static String _defaultContent(String summaryId) =>
      '# 새 정리본\n\n아직 내용이 없습니다. 편집을 시작하여 내용을 추가해보세요.';

  static Map<String, dynamic> _defaultTranslatedData(String summaryId) => {
        'title': '번역본',
        'sections': [],
        'keywords': [],
      };

  static const Map<String, SummaryContentData> _data = {
    // HY AI-DEA
    'sub1_sum1': SummaryContentData(
      content: '''# The Strategic Lean Startup Framework

The Lean Canvas is an agile, one-page business plan framework designed for high-uncertainty environments. It deconstructs a business concept into nine actionable building blocks to prioritize problems, solutions, and unique value propositions over traditional planning.

## Key Concepts
- Problem & Solution alignment
- Unique Value Proposition (UVP)
- Unfair Advantage''',
      translatedData: {
        'title': 'Section 01: The Lean Canvas Framework',
        'sections': [
          {
            'heading': '1. Problem & Solution Alignment',
            'items': [
              {'en': "Structural Change: 'Key Partners' and 'Key Activities' are replaced with 'Problem' and 'Solution'.", 'ko': "구조적 변화: '핵심 파트너'와 '핵심 활동'이 '문제'와 '해결책'으로 대체됩니다."},
              {'en': "The Top 3 Problems: Startups must list the most critical 'hair on fire' problems.", 'ko': '상위 3가지 문제: 스타트업은 가장 시급한 문제들을 나열해야 합니다.'},
            ]
          },
          {
            'heading': '2. Unique Value & Unfair Advantage',
            'items': [
              {'en': 'Unique Value Proposition (UVP): A single, compelling message explaining why the product is different.', 'ko': '고유 가치 제안 (UVP): 제품이 왜 다른지 설명하는 하나의 설득력 있는 메시지입니다.'},
            ]
          }
        ],
        'keywords': ['#Lean Canvas', '#Startup', '#Market Reach'],
      },
      keywords: ['#Lean Canvas', '#Startup', '#Market Reach', '#UVP', '#Business Model'],
      aiDefaultAnswer: '압도적 우위(Unfair Advantage)는 경쟁자가 쉽게 모방할 수 없는 독점적 자산을 의미합니다.',
    ),
    'sub1_sum2': SummaryContentData(
      content: '''# AI Basic

Artificial Intelligence fundamentals for business applications. Understanding the core concepts of machine learning and how AI can transform decision-making processes.

## Core Topics
- Machine Learning basics
- Neural Networks introduction
- AI Ethics and bias''',
      translatedData: {
        'title': 'AI 기초',
        'sections': [
          {'heading': '1. 머신러닝 기초', 'items': [{'en': 'ML enables systems to learn from data.', 'ko': '머신러닝은 시스템이 데이터로부터 학습할 수 있게 합니다.'}]},
          {'heading': '2. AI 윤리', 'items': [{'en': 'Consider bias and fairness in AI systems.', 'ko': 'AI 시스템에서 편향과 공정성을 고려해야 합니다.'}]}
        ],
        'keywords': ['#AI', '#Machine Learning', '#Ethics'],
      },
      keywords: ['#AI', '#Machine Learning', '#Neural Network', '#Ethics', '#Automation'],
      aiDefaultAnswer: 'AI(인공지능)는 인간의 학습, 추론, 문제 해결 능력을 모방하는 기술입니다. 머신러닝은 그 핵심 구성 요소입니다.',
    ),
    'sub1_sum3': SummaryContentData(
      content: '''# MVP (Minimum Viable Product)

Building the smallest version of your product that delivers core value to early adopters. MVP helps validate hypotheses with minimal resources before scaling.

## MVP Principles
- Build-Measure-Learn loop
- Customer feedback early
- Iterate quickly''',
      translatedData: {
        'title': 'MVP 최소 기능 제품',
        'sections': [
          {'heading': '1. Build-Measure-Learn', 'items': [{'en': 'Rapid iteration based on real user data.', 'ko': '실제 사용자 데이터 기반의 빠른 반복.'}]},
          {'heading': '2. 핵심 가치 검증', 'items': [{'en': 'Focus on one core problem to solve.', 'ko': '해결할 하나의 핵심 문제에 집중하세요.'}]}
        ],
        'keywords': ['#MVP', '#Lean', '#Validation'],
      },
      keywords: ['#MVP', '#Lean Startup', '#Validation', '#Product Development', '#Iteration'],
      aiDefaultAnswer: 'MVP는 고객의 핵심 문제를 해결하는 최소한의 기능만 갖춘 제품입니다. 빠른 검증과 학습을 목표로 합니다.',
    ),
    // 데이터베이스
    'sub2_sum1': SummaryContentData(
      content: '''# SQL 기초 정리

관계형 데이터베이스의 핵심 질의 언어인 SQL의 기초 개념. SELECT, INSERT, UPDATE, DELETE 및 JOIN 연산의 활용.

## 주요 문법
- DDL: CREATE, ALTER, DROP
- DML: SELECT, INSERT, UPDATE, DELETE
- DCL: GRANT, REVOKE''',
      translatedData: {
        'title': 'SQL 기초',
        'sections': [
          {'heading': '1. SELECT 문', 'items': [{'en': 'SELECT retrieves data from tables.', 'ko': 'SELECT는 테이블에서 데이터를 조회합니다.'}]},
          {'heading': '2. JOIN', 'items': [{'en': 'JOIN combines rows from multiple tables.', 'ko': 'JOIN은 여러 테이블의 행을 결합합니다.'}]}
        ],
        'keywords': ['#SQL', '#Database', '#Query'],
      },
      keywords: ['#SQL', '#DDL', '#DML', '#JOIN', '#Database'],
      aiDefaultAnswer: 'SQL의 SELECT 문은 FROM 절에 지정한 테이블에서 WHERE 조건에 맞는 데이터를 조회합니다. ORDER BY로 정렬할 수 있습니다.',
    ),
    'sub2_sum2': SummaryContentData(
      content: '''# 정규화 이론 요약

데이터베이스 정규화는 데이터 중복을 줄이고 무결성을 유지하기 위한 설계 기법. 1NF, 2NF, 3NF, BCNF의 단계적 적용.

## 정규형
- 1NF: 원자적 값
- 2NF: 부분 종속 제거
- 3NF: 이행 종속 제거''',
      translatedData: {
        'title': '정규화 이론',
        'sections': [
          {'heading': '1. 1NF', 'items': [{'en': 'All attributes must contain atomic values.', 'ko': '모든 속성은 원자적 값을 가져야 합니다.'}]},
          {'heading': '2. 2NF와 3NF', 'items': [{'en': 'Remove partial and transitive dependencies.', 'ko': '부분 종속과 이행 종속을 제거합니다.'}]}
        ],
        'keywords': ['#Normalization', '#1NF', '#2NF', '#3NF'],
      },
      keywords: ['#정규화', '#1NF', '#2NF', '#3NF', '#BCNF', '#데이터무결성'],
      aiDefaultAnswer: '정규화는 데이터 중복을 최소화하고 이상(anomaly)을 방지하는 데이터베이스 설계 과정입니다. 1NF부터 단계적으로 적용합니다.',
    ),
    // 공업경제학
    'sub3_sum1': SummaryContentData(
      content: '''# 수요공급 분석

시장 경제의 기본 메커니즘. 수요곡선과 공급곡선, 균형가격, 탄력성의 개념과 응용.

## 핵심 개념
- 수요의 법칙
- 공급의 법칙
- 시장 균형''',
      translatedData: {
        'title': '수요와 공급',
        'sections': [
          {'heading': '1. 수요의 법칙', 'items': [{'en': 'Price and quantity demanded are inversely related.', 'ko': '가격과 수요량은 반비례 관계입니다.'}]},
          {'heading': '2. 시장 균형', 'items': [{'en': 'Equilibrium occurs where supply meets demand.', 'ko': '균형은 공급과 수요가 일치하는 점에서 발생합니다.'}]}
        ],
        'keywords': ['#Demand', '#Supply', '#Equilibrium'],
      },
      keywords: ['#수요', '#공급', '#균형가격', '#탄력성', '#시장'],
      aiDefaultAnswer: '수요의 법칙에 따르면 가격이 오르면 수요량이 감소하고, 가격이 내리면 수요량이 증가합니다. 공급은 그 반대입니다.',
    ),
    'sub3_sum2': SummaryContentData(
      content: '''# 시장구조와 가격전략

완전경쟁, 독점, 과점, 독점적 경쟁의 시장 구조별 특성. 기업의 가격결정 전략과 시장력 분석.

## 시장 구조
- 완전경쟁
- 독점
- 과점
- 독점적 경쟁''',
      translatedData: {
        'title': '시장구조와 가격전략',
        'sections': [
          {'heading': '1. 시장구조 유형', 'items': [{'en': 'Market structure affects pricing power.', 'ko': '시장구조가 가격결정력에 영향을 미칩니다.'}]},
          {'heading': '2. 가격전략', 'items': [{'en': 'Price discrimination, bundling, penetration pricing.', 'ko': '가격차별화, 묶음판매, 시장침투가격 등이 있습니다.'}]}
        ],
        'keywords': ['#Market Structure', '#Pricing', '#Monopoly'],
      },
      keywords: ['#시장구조', '#완전경쟁', '#독점', '#과점', '#가격전략'],
      aiDefaultAnswer: '독점 시장에서는 단일 판매자가 시장을 지배하여 가격결정력을 가집니다. 완전경쟁 시장에서는 가격 수용자입니다.',
    ),
  };
}
