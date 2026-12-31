import 'dart:convert';

enum PostStatus {
  pendingReview,
  scheduled,
  paused,
  published,
  rejected;

  String get label => switch (this) {
    PostStatus.pendingReview => 'Chờ duyệt',
    PostStatus.scheduled => 'Đã lên lịch',
    PostStatus.paused => 'Tạm hoãn',
    PostStatus.published => 'Đã đăng',
    PostStatus.rejected => 'Đã loại',
  };
}

enum PostFormat {
  mythFact,
  mechanism,
  redFlag,
  lifestyle,
  psychology;

  String get label => switch (this) {
    PostFormat.mythFact => 'Giải mã hiểu lầm',
    PostFormat.mechanism => 'Cơ chế sinh lý',
    PostFormat.redFlag => 'Khi nào cần khám',
    PostFormat.lifestyle => 'Lối sống & Dự phòng',
    PostFormat.psychology => 'Tâm lý & Kết nối',
  };
}

enum CardTemplate {
  editorial,
  mythVsFact,
  nightTeal;

  String get label => switch (this) {
    CardTemplate.editorial => 'Tạp chí',
    CardTemplate.mythVsFact => 'So sánh',
    CardTemplate.nightTeal => 'Bản đêm 22h',
  };
}

/// 6 curated publication-grade color themes so consecutive Threads posts
/// feel lively, distinct, and editorial rather than monotonous green.
enum CardPalette {
  oxfordNavy,
  lancetBurgundy,
  warmTerracotta,
  editorialPlum,
  clinicalTeal,
  midnightGold;

  String get label => switch (this) {
    CardPalette.oxfordNavy => 'Navy',
    CardPalette.lancetBurgundy => 'Đỏ rượu',
    CardPalette.warmTerracotta => 'Cam đất',
    CardPalette.editorialPlum => 'Tím mận',
    CardPalette.clinicalTeal => 'Xanh ngọc',
    CardPalette.midnightGold => 'Đêm 22h',
  };

  bool get isDark => this == CardPalette.midnightGold;
}

enum ScientificVisualType {
  barChart,
  horizontalBar,
  lineChart,
  table;

  String get label => switch (this) {
    ScientificVisualType.barChart => 'Biểu đồ cột',
    ScientificVisualType.horizontalBar => 'Cột ngang',
    ScientificVisualType.lineChart => 'Biểu đồ đường',
    ScientificVisualType.table => 'Bảng khoa học',
  };

  String get shortLabel => switch (this) {
    ScientificVisualType.barChart => 'Cột',
    ScientificVisualType.horizontalBar => 'Ngang',
    ScientificVisualType.lineChart => 'Đường',
    ScientificVisualType.table => 'Bảng',
  };
}

enum IllustrationKind {
  circadian,
  hormone,
  vascular,
  shield,
  mindBalance,
  cellCycle,
  wellness,
  clinicalCheck;

  String get label => switch (this) {
    IllustrationKind.circadian => 'Nhịp sinh học',
    IllustrationKind.hormone => 'Cân bằng nội tiết',
    IllustrationKind.vascular => 'Tuần hoàn mạch máu',
    IllustrationKind.shield => 'Dự phòng an toàn',
    IllustrationKind.mindBalance => 'Tâm lý & Thần kinh',
    IllustrationKind.cellCycle => 'Chu kỳ sinh học',
    IllustrationKind.wellness => 'Lối sống lành mạnh',
    IllustrationKind.clinicalCheck => 'Khuyến nghị lâm sàng',
  };
}

/// Extracts the first numeric value from strings like "5,4 phút", "20", "69%",
/// "~15.5", or "10–15%" so charts ALWAYS scale accurately from user input.
double? extractNumberFromText(String raw) {
  final normalized = raw.trim().replaceAll(',', '.');
  final match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(normalized);
  if (match == null) return null;
  return double.tryParse(match.group(0)!);
}

class ChartDataPoint {
  const ChartDataPoint({
    required this.label,
    required this.value,
    this.displayValue = '',
    this.highlight = false,
  });

  final String label;
  final double value;
  final String displayValue;
  final bool highlight;

  /// Always returns a reliable numeric value for plotting. If `value` is 0
  /// (e.g., from legacy pipe-edited points where displayValue held "20" or
  /// "5,4"), automatically parses `displayValue` so charts redraw accurately!
  double get effectiveValue {
    if (value > 0) return value;
    final parsed = extractNumberFromText(displayValue);
    if (parsed != null && parsed > 0) return parsed;
    return value;
  }

  String get formattedValue {
    if (displayValue.trim().isNotEmpty) return displayValue.trim();
    final v = effectiveValue;
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(1).replaceAll('.', ',');
  }

  ChartDataPoint copyWith({
    String? label,
    double? value,
    String? displayValue,
    bool? highlight,
  }) {
    return ChartDataPoint(
      label: label ?? this.label,
      value: value ?? this.value,
      displayValue: displayValue ?? this.displayValue,
      highlight: highlight ?? this.highlight,
    );
  }

  Map<String, dynamic> toJson() => {
    'label': label,
    'value': effectiveValue,
    'displayValue': displayValue,
    'highlight': highlight,
  };

  factory ChartDataPoint.fromJson(Map<String, dynamic> json) {
    final display = (json['displayValue'] as String?) ?? '';
    final rawVal = (json['value'] as num?)?.toDouble() ?? 0;
    final resolvedVal =
        rawVal > 0 ? rawVal : (extractNumberFromText(display) ?? rawVal);
    return ChartDataPoint(
      label: (json['label'] as String?) ?? '',
      value: resolvedVal,
      displayValue: display,
      highlight: (json['highlight'] as bool?) ?? false,
    );
  }
}

class ScientificFigure {
  const ScientificFigure({
    required this.type,
    required this.caption,
    this.unit = '',
    this.sourceNote = '',
    this.points = const [],
    this.tableHeaders = const [],
    this.tableRows = const [],
    this.referenceLineValue,
    this.referenceLineLabel = '',
  });

  final ScientificVisualType type;
  final String caption;
  final String unit;
  final String sourceNote;
  final List<ChartDataPoint> points;
  final List<String> tableHeaders;
  final List<List<String>> tableRows;
  final double? referenceLineValue;
  final String referenceLineLabel;

  bool get hasChartData => points.length >= 2;
  bool get hasTableData => tableHeaders.length >= 2 && tableRows.isNotEmpty;

  ScientificFigure copyWith({
    ScientificVisualType? type,
    String? caption,
    String? unit,
    String? sourceNote,
    List<ChartDataPoint>? points,
    List<String>? tableHeaders,
    List<List<String>>? tableRows,
    double? referenceLineValue,
    bool clearReferenceLine = false,
    String? referenceLineLabel,
  }) {
    return ScientificFigure(
      type: type ?? this.type,
      caption: caption ?? this.caption,
      unit: unit ?? this.unit,
      sourceNote: sourceNote ?? this.sourceNote,
      points: points ?? this.points,
      tableHeaders: tableHeaders ?? this.tableHeaders,
      tableRows: tableRows ?? this.tableRows,
      referenceLineValue: clearReferenceLine
          ? null
          : (referenceLineValue ?? this.referenceLineValue),
      referenceLineLabel: referenceLineLabel ?? this.referenceLineLabel,
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'caption': caption,
    'unit': unit,
    'sourceNote': sourceNote,
    'points': points.map((e) => e.toJson()).toList(),
    'tableHeaders': tableHeaders,
    'tableRows': tableRows,
    'referenceLineValue': referenceLineValue,
    'referenceLineLabel': referenceLineLabel,
  };

  factory ScientificFigure.fromJson(Map<String, dynamic> json) {
    final rawRows = (json['tableRows'] as List<dynamic>?) ?? const [];
    final parsedRows = rawRows
        .whereType<List<dynamic>>()
        .map((row) => row.map((cell) => cell.toString()).toList())
        .toList();

    return ScientificFigure(
      type: ScientificVisualType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ScientificVisualType.barChart,
      ),
      caption: (json['caption'] as String?) ?? '',
      unit: (json['unit'] as String?) ?? '',
      sourceNote: (json['sourceNote'] as String?) ?? '',
      points: ((json['points'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ChartDataPoint.fromJson)
          .toList(),
      tableHeaders: ((json['tableHeaders'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      tableRows: parsedRows,
      referenceLineValue: (json['referenceLineValue'] as num?)?.toDouble(),
      referenceLineLabel: (json['referenceLineLabel'] as String?) ?? '',
    );
  }

  factory ScientificFigure.fallbackFromPost(ThreadPost post) {
    final source = post.citations.isNotEmpty
        ? post.citations.first.source
        : 'Tổng hợp y văn lâm sàng';
    final bullets = post.cardBullets;
    final rows = <List<String>>[];
    for (var i = 0; i < bullets.length; i++) {
      rows.add(['Điểm ${i + 1}', bullets[i]]);
    }
    if (rows.isEmpty) {
      rows.add(['Khuyến nghị', 'Tham vấn bác sĩ chuyên khoa khi cần']);
    }
    return ScientificFigure(
      type: ScientificVisualType.table,
      caption: 'TÓM TẮT BẰNG CHỨNG LÂM SÀNG',
      sourceNote: 'Nguồn: $source',
      tableHeaders: const ['Hạng mục', 'Ghi nhận y khoa'],
      tableRows: rows,
      points: const [
        ChartDataPoint(label: 'Cơ bản', value: 40, displayValue: '40%'),
        ChartDataPoint(
          label: 'Cải thiện',
          value: 75,
          displayValue: '75%',
          highlight: true,
        ),
        ChartDataPoint(label: 'Mục tiêu', value: 90, displayValue: '90%'),
      ],
    );
  }
}

class Citation {
  const Citation({
    required this.title,
    required this.source,
    this.url = '',
  });

  final String title;
  final String source;
  final String url;

  Map<String, dynamic> toJson() => {
    'title': title,
    'source': source,
    'url': url,
  };

  factory Citation.fromJson(Map<String, dynamic> json) => Citation(
    title: (json['title'] as String?) ?? '',
    source: (json['source'] as String?) ?? '',
    url: (json['url'] as String?) ?? '',
  );
}

class TopicBatch {
  const TopicBatch({
    required this.id,
    required this.title,
    required this.category,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String category;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'createdAt': createdAt.toIso8601String(),
  };

  factory TopicBatch.fromJson(Map<String, dynamic> json) => TopicBatch(
    id: json['id'] as String,
    title: json['title'] as String,
    category: (json['category'] as String?) ?? 'Y học giới tính',
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

class ThreadPost {
  const ThreadPost({
    required this.id,
    required this.topicId,
    required this.topicTitle,
    required this.batchIndex,
    required this.format,
    required this.mainText,
    required this.reply1Text,
    required this.citations,
    required this.cardTemplate,
    this.cardPalette,
    required this.cardBadge,
    required this.cardTitle,
    required this.cardBullets,
    required this.illustrationKind,
    required this.aiImagePrompt,
    this.aiImagePath,
    this.scientificFigure,
    required this.safetyNote,
    this.isSafe = true,
    required this.status,
    this.scheduledAt,
    this.publishedAt,
    required this.createdAt,
  });

  final String id;
  final String topicId;
  final String topicTitle;
  final int batchIndex;
  final PostFormat format;
  final String mainText;
  final String reply1Text;
  final List<Citation> citations;
  final CardTemplate cardTemplate;
  final CardPalette? cardPalette;
  final String cardBadge;
  final String cardTitle;
  final List<String> cardBullets;
  final IllustrationKind illustrationKind;
  final String aiImagePrompt;
  final String? aiImagePath;
  final ScientificFigure? scientificFigure;
  final String safetyNote;
  final bool isSafe;
  final PostStatus status;
  final DateTime? scheduledAt;
  final DateTime? publishedAt;
  final DateTime createdAt;

  int get utf8Length => utf8.encode(mainText).length;
  int get charLength => mainText.runes.length;

  ScientificFigure get effectiveFigure =>
      scientificFigure ?? ScientificFigure.fallbackFromPost(this);

  /// Rotates naturally across diverse editorial palettes by batch index so
  /// posts don't all look the same green!
  CardPalette get effectivePalette {
    if (cardPalette != null) return cardPalette!;
    if (cardTemplate == CardTemplate.nightTeal) return CardPalette.midnightGold;
    const rotation = [
      CardPalette.oxfordNavy,
      CardPalette.lancetBurgundy,
      CardPalette.warmTerracotta,
      CardPalette.editorialPlum,
      CardPalette.clinicalTeal,
    ];
    return rotation[(batchIndex - 1).abs() % rotation.length];
  }

  ThreadPost copyWith({
    String? id,
    String? topicId,
    String? topicTitle,
    int? batchIndex,
    PostFormat? format,
    String? mainText,
    String? reply1Text,
    List<Citation>? citations,
    CardTemplate? cardTemplate,
    CardPalette? cardPalette,
    String? cardBadge,
    String? cardTitle,
    List<String>? cardBullets,
    IllustrationKind? illustrationKind,
    String? aiImagePrompt,
    String? aiImagePath,
    bool clearAiImagePath = false,
    ScientificFigure? scientificFigure,
    String? safetyNote,
    bool? isSafe,
    PostStatus? status,
    DateTime? scheduledAt,
    bool clearScheduledAt = false,
    DateTime? publishedAt,
    DateTime? createdAt,
  }) {
    return ThreadPost(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      topicTitle: topicTitle ?? this.topicTitle,
      batchIndex: batchIndex ?? this.batchIndex,
      format: format ?? this.format,
      mainText: mainText ?? this.mainText,
      reply1Text: reply1Text ?? this.reply1Text,
      citations: citations ?? this.citations,
      cardTemplate: cardTemplate ?? this.cardTemplate,
      cardPalette: cardPalette ?? this.cardPalette,
      cardBadge: cardBadge ?? this.cardBadge,
      cardTitle: cardTitle ?? this.cardTitle,
      cardBullets: cardBullets ?? this.cardBullets,
      illustrationKind: illustrationKind ?? this.illustrationKind,
      aiImagePrompt: aiImagePrompt ?? this.aiImagePrompt,
      aiImagePath: clearAiImagePath ? null : (aiImagePath ?? this.aiImagePath),
      scientificFigure: scientificFigure ?? this.scientificFigure,
      safetyNote: safetyNote ?? this.safetyNote,
      isSafe: isSafe ?? this.isSafe,
      status: status ?? this.status,
      scheduledAt: clearScheduledAt ? null : (scheduledAt ?? this.scheduledAt),
      publishedAt: publishedAt ?? this.publishedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'topicId': topicId,
    'topicTitle': topicTitle,
    'batchIndex': batchIndex,
    'format': format.name,
    'mainText': mainText,
    'reply1Text': reply1Text,
    'citations': citations.map((e) => e.toJson()).toList(),
    'cardTemplate': cardTemplate.name,
    'cardPalette': cardPalette?.name,
    'cardBadge': cardBadge,
    'cardTitle': cardTitle,
    'cardBullets': cardBullets,
    'illustrationKind': illustrationKind.name,
    'aiImagePrompt': aiImagePrompt,
    'aiImagePath': aiImagePath,
    'scientificFigure': scientificFigure?.toJson(),
    'safetyNote': safetyNote,
    'isSafe': isSafe,
    'status': status.name,
    'scheduledAt': scheduledAt?.toIso8601String(),
    'publishedAt': publishedAt?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory ThreadPost.fromJson(Map<String, dynamic> json) {
    final rawFig = json['scientificFigure'];
    final rawPalette = json['cardPalette'] as String?;
    return ThreadPost(
      id: json['id'] as String,
      topicId: (json['topicId'] as String?) ?? '',
      topicTitle: (json['topicTitle'] as String?) ?? '',
      batchIndex: (json['batchIndex'] as int?) ?? 1,
      format: PostFormat.values.firstWhere(
        (e) => e.name == json['format'],
        orElse: () => PostFormat.mechanism,
      ),
      mainText: (json['mainText'] as String?) ?? '',
      reply1Text: (json['reply1Text'] as String?) ?? '',
      citations: ((json['citations'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Citation.fromJson)
          .toList(),
      cardTemplate: CardTemplate.values.firstWhere(
        (e) => e.name == json['cardTemplate'],
        orElse: () => CardTemplate.editorial,
      ),
      cardPalette: rawPalette == null
          ? null
          : CardPalette.values.firstWhere(
              (e) => e.name == rawPalette,
              orElse: () => CardPalette.oxfordNavy,
            ),
      cardBadge: (json['cardBadge'] as String?) ?? 'Y HỌC GIỚI TÍNH',
      cardTitle: (json['cardTitle'] as String?) ?? '',
      cardBullets: ((json['cardBullets'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      illustrationKind: IllustrationKind.values.firstWhere(
        (e) => e.name == json['illustrationKind'],
        orElse: () => IllustrationKind.clinicalCheck,
      ),
      aiImagePrompt: (json['aiImagePrompt'] as String?) ?? '',
      aiImagePath: json['aiImagePath'] as String?,
      scientificFigure: rawFig is Map<String, dynamic>
          ? ScientificFigure.fromJson(rawFig)
          : null,
      safetyNote: (json['safetyNote'] as String?) ?? 'An toàn chính sách Meta',
      isSafe: (json['isSafe'] as bool?) ?? true,
      status: PostStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => PostStatus.pendingReview,
      ),
      scheduledAt: json['scheduledAt'] != null
          ? DateTime.tryParse(json['scheduledAt'] as String)
          : null,
      publishedAt: json['publishedAt'] != null
          ? DateTime.tryParse(json['publishedAt'] as String)
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }
}

class StudioSettings {
  static const defaultGitHubUpdateUrl =
      'https://raw.githubusercontent.com/paven1910-cloud/bsngoc-threads-studio/releases/latest.json';

  const StudioSettings({
    this.handle = '@bsngocyhgt',
    this.authorFooter = 'BS. Ngọc • Y học giới tính',
    this.defaultDisclaimer =
        'Lưu ý: Thông tin mang tính giáo dục y khoa, không thay thế việc thăm khám và chẩn đoán trực tiếp của bác sĩ chuyên khoa.',
    this.intervalDays = 3,
    this.scheduleHour = 22,
    this.scheduleMinute = 0,
    this.geminiApiKey = '',
    this.enableAiIllustration = false,
    this.textModel = 'gemini-helium',
    this.imageModel = 'gemini-nano-banana-2.1',
    this.updateFeedUrl = defaultGitHubUpdateUrl,
  });

  final String handle;
  final String authorFooter;
  final String defaultDisclaimer;
  final int intervalDays;
  final int scheduleHour;
  final int scheduleMinute;
  final String geminiApiKey;
  final bool enableAiIllustration;
  final String textModel;
  final String imageModel;
  final String updateFeedUrl;

  String get effectiveUpdateFeedUrl {
    final v = updateFeedUrl.trim();
    if (v.isEmpty || v.contains('/releases/latest/download/')) {
      return defaultGitHubUpdateUrl;
    }
    return v;
  }

  bool get hasGeminiKey => geminiApiKey.trim().isNotEmpty;

  String get formattedTime =>
      '${scheduleHour.toString().padLeft(2, '0')}:${scheduleMinute.toString().padLeft(2, '0')}';

  StudioSettings copyWith({
    String? handle,
    String? authorFooter,
    String? defaultDisclaimer,
    int? intervalDays,
    int? scheduleHour,
    int? scheduleMinute,
    String? geminiApiKey,
    bool? enableAiIllustration,
    String? textModel,
    String? imageModel,
    String? updateFeedUrl,
  }) {
    return StudioSettings(
      handle: handle ?? this.handle,
      authorFooter: authorFooter ?? this.authorFooter,
      defaultDisclaimer: defaultDisclaimer ?? this.defaultDisclaimer,
      intervalDays: intervalDays ?? this.intervalDays,
      scheduleHour: scheduleHour ?? this.scheduleHour,
      scheduleMinute: scheduleMinute ?? this.scheduleMinute,
      geminiApiKey: geminiApiKey ?? this.geminiApiKey,
      enableAiIllustration: enableAiIllustration ?? this.enableAiIllustration,
      textModel: textModel ?? this.textModel,
      imageModel: imageModel ?? this.imageModel,
      updateFeedUrl: updateFeedUrl ?? this.updateFeedUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'handle': handle,
    'authorFooter': authorFooter,
    'defaultDisclaimer': defaultDisclaimer,
    'intervalDays': intervalDays,
    'scheduleHour': scheduleHour,
    'scheduleMinute': scheduleMinute,
    'geminiApiKey': geminiApiKey,
    'enableAiIllustration': enableAiIllustration,
    'textModel': textModel,
    'imageModel': imageModel,
    'updateFeedUrl': updateFeedUrl,
  };

  factory StudioSettings.fromJson(Map<String, dynamic> json) {
    final savedFeed = ((json['updateFeedUrl'] as String?) ?? '').trim();
    return StudioSettings(
      handle: (json['handle'] as String?) ?? '@bsngocyhgt',
      authorFooter:
          (json['authorFooter'] as String?) ?? 'BS. Ngọc • Y học giới tính',
      defaultDisclaimer: (json['defaultDisclaimer'] as String?) ??
          'Lưu ý: Thông tin mang tính giáo dục y khoa, không thay thế việc thăm khám và chẩn đoán trực tiếp của bác sĩ chuyên khoa.',
      intervalDays: (json['intervalDays'] as int?) ?? 3,
      scheduleHour: (json['scheduleHour'] as int?) ?? 22,
      scheduleMinute: (json['scheduleMinute'] as int?) ?? 0,
      geminiApiKey: (json['geminiApiKey'] as String?) ?? '',
      enableAiIllustration: (json['enableAiIllustration'] as bool?) ?? false,
      textModel: (json['textModel'] as String?) ?? 'gemini-helium',
      imageModel: (json['imageModel'] as String?) ?? 'gemini-nano-banana-2.1',
      updateFeedUrl: savedFeed.isEmpty ? defaultGitHubUpdateUrl : savedFeed,
    );
  }
}
