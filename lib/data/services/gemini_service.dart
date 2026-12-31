import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../../domain/models/app_models.dart';

class GeminiService {
  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1/interactions';
  static const _betaBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta/interactions';
  static const _uuid = Uuid();

  Future<List<ThreadPost>> generateTopicBatch({
    required String topicId,
    required String topicTitle,
    required String category,
    required StudioSettings settings,
    int count = 10,
  }) async {
    final apiKey = settings.geminiApiKey.trim();
    if (apiKey.isEmpty) {
      throw Exception(
        'Chưa nhập Gemini API Key. Vào tab Kênh → Cài đặt để dán khóa miễn phí từ Google AI Studio.',
      );
    }

    final systemInstruction = '''
Bạn là chuyên gia Y học Giới tính & Nam học/Phụ khoa viết nội dung giáo dục sức khỏe chuẩn mực bằng tiếng Việt cho kênh Threads ${settings.handle}.

NGUYÊN TẮC BẮT BUỘC:
1. Giọng văn: Chuyên gia điềm đạm, khách quan, dễ hiểu, tôn trọng người đọc, dựa trên y học chứng cứ (PubMed, WHO, CDC, EAU, ACOG, ISSM, Bộ Y tế).
2. An toàn y khoa & Chính sách Meta:
   - Sử dụng thuật ngữ y học chính xác, trung tính.
   - TUYỆT ĐỐI KHÔNG giật tít phản cảm, không từ ngữ dung tục, không kê đơn thuốc cụ thể hay liều dùng cá nhân hóa.
3. Độ dài Threads:
   - "mainText" PHẢI <= 440 ký tự (rất ít hoặc không dùng emoji để tránh vượt giới hạn 500 byte của Threads).
   - "reply1Text" chứa danh sách 1-2 nguồn tham khảo y khoa thực tế và kết thúc bằng đúng dòng khuyến cáo: "${settings.defaultDisclaimer}".
4. Đa dạng 10 góc tiếp cận không trùng lặp:
   - 2 bài "mythFact" (Giải mã hiểu lầm)
   - 2 bài "mechanism" (Cơ chế sinh lý dễ hiểu)
   - 2 bài "redFlag" (Dấu hiệu & Khi nào cần đi khám)
   - 2 bài "lifestyle" (Lối sống & Dự phòng dựa trên bằng chứng)
   - 2 bài "psychology" (Tâm lý tình dục & Giao tiếp)
5. Dữ liệu thẻ Infographic + BIỂU ĐỒ / BẢNG KHOA HỌC cho từng bài:
   - Mỗi bài PHẢI đi kèm một "scientificFigure" theo phong cách hình/bảng nghiên cứu tạp chí y khoa (The Lancet, NEJM, JAMA) — đa dạng giữa 4 kiểu: "barChart" (biểu đồ cột), "horizontalBar" (cột ngang tỷ lệ), "lineChart" (biểu đồ đường diễn tiến), và "table" (bảng so sánh lâm sàng 2-3 cột, 3 hàng).
   - Số liệu phải trung thực theo nghiên cứu được trích dẫn (hoặc ghi rõ mô phỏng/khuyến nghị chuẩn nếu là bảng lâm sàng).
   - Nhãn ngắn gọn súc tích để vẽ vừa đẹp trên thẻ di động (label <= 14 ký tự, ô bảng ngắn gọn <= 6 từ).
   - "cardBadge": 2-5 từ IN HOA (VD: "Y HỌC GIỚI TÍNH • NỘI TIẾT")
   - "cardTitle": Tiêu đề tiếng Việt ngắn gọn sắc nét (7-12 từ)
   - "cardBullets": Đúng 3 ý chốt rất ngắn (mỗi ý <= 12 từ)
   - "cardTemplate": Chọn một trong ["editorial", "mythVsFact", "nightTeal"]
   - "aiImagePrompt": Mô tả bằng tiếng Anh để vẽ biểu đồ / sơ đồ tạp chí khoa học tối giản (academic medical journal figure, clean white paper, fine ink lines, clinical teal accent, NO cartoon, NO human bodies, NO glossy 3D AI look).

TRẢ VỀ DUY NHẤT MỘT JSON OBJECT HỢP LỆ THEO CẤU TRÚC:
{
  "posts": [
    {
      "format": "mythFact | mechanism | redFlag | lifestyle | psychology",
      "mainText": "...",
      "reply1Text": "📚 Nguồn tham khảo:\\n• ...\\n\\n${settings.defaultDisclaimer}",
      "citations": [
        {"title": "...", "source": "PubMed / WHO / EAU...", "url": "https://..."}
      ],
      "cardTemplate": "editorial | mythVsFact | nightTeal",
      "cardBadge": "...",
      "cardTitle": "...",
      "cardBullets": ["...", "...", "..."],
      "scientificFigure": {
        "type": "barChart | horizontalBar | lineChart | table",
        "caption": "HÌNH 1 • ...",
        "unit": "phút | % | nmol/L | ...",
        "sourceNote": "Nguồn: Tên tác giả / Hướng dẫn lâm sàng",
        "referenceLineValue": null,
        "referenceLineLabel": "",
        "points": [
          {"label": "Nhãn 1", "value": 3.0, "displayValue": "3,0", "highlight": false},
          {"label": "Nhãn 2", "value": 5.4, "displayValue": "5,4", "highlight": true},
          {"label": "Nhãn 3", "value": 9.2, "displayValue": "9,2", "highlight": false}
        ],
        "tableHeaders": ["Tiêu chí", "Ghi nhận", "Khuyến nghị"],
        "tableRows": [
          ["Hàng 1", "...", "..."],
          ["Hàng 2", "...", "..."],
          ["Hàng 3", "...", "..."]
        ]
      },
      "aiImagePrompt": "...",
      "safetyNote": "An toàn chính sách Meta • ..."
    }
  ]
}
''';

    final userPrompt =
        'Hãy tra cứu y văn mới nhất và viết đúng $count bài đăng Threads tiếng Việt (không trùng lặp ý) về chủ đề: "$topicTitle" (chuyên mục: $category), mỗi bài kèm scientificFigure kiểu biểu đồ cột/ngang/đường hoặc bảng khoa học chuẩn nghiên cứu. Trả về đúng JSON hợp lệ, không thêm lời dẫn bên ngoài.';

    String rawText;
    try {
      rawText = await _callTextInteraction(
        apiKey: apiKey,
        model: settings.textModel,
        systemInstruction: systemInstruction,
        prompt: userPrompt,
        useGoogleSearch: true,
      );
    } catch (_) {
      rawText = await _callTextInteraction(
        apiKey: apiKey,
        model: settings.textModel,
        systemInstruction: systemInstruction,
        prompt: userPrompt,
        useGoogleSearch: false,
      );
    }

    final jsonMap = _extractJsonObject(rawText);
    final rawList = (jsonMap['posts'] as List<dynamic>?) ?? const [];
    if (rawList.isEmpty) {
      throw Exception(
        'AI không trả về danh sách bài viết hợp lệ. Vui lòng thử lại.',
      );
    }

    final now = DateTime.now();
    final results = <ThreadPost>[];
    for (var i = 0; i < rawList.length; i++) {
      final item = rawList[i];
      if (item is! Map<String, dynamic>) continue;

      final mainText = ((item['mainText'] as String?) ?? '').trim();
      var reply1Text = ((item['reply1Text'] as String?) ?? '').trim();
      if (reply1Text.isEmpty) {
        reply1Text =
            '📚 Nguồn tham khảo y khoa.\n\n${settings.defaultDisclaimer}';
      } else if (!reply1Text.contains('không thay thế')) {
        reply1Text = '$reply1Text\n\n${settings.defaultDisclaimer}';
      }

      final bullets = ((item['cardBullets'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .take(3)
          .toList();

      final citations = ((item['citations'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Citation.fromJson)
          .toList();

      final rawFig = item['scientificFigure'];
      final scientificFigure = rawFig is Map<String, dynamic>
          ? ScientificFigure.fromJson(rawFig)
          : null;

      results.add(
        ThreadPost(
          id: _uuid.v4(),
          topicId: topicId,
          topicTitle: topicTitle,
          batchIndex: i + 1,
          format: PostFormat.values.firstWhere(
            (e) => e.name == item['format'],
            orElse: () => PostFormat.values[i % PostFormat.values.length],
          ),
          mainText: mainText,
          reply1Text: reply1Text,
          citations: citations,
          cardTemplate: CardTemplate.values.firstWhere(
            (e) => e.name == item['cardTemplate'],
            orElse: () => i % 3 == 0
                ? CardTemplate.editorial
                : (i % 3 == 1
                    ? CardTemplate.mythVsFact
                    : CardTemplate.nightTeal),
          ),
          cardBadge: ((item['cardBadge'] as String?) ?? category.toUpperCase())
              .toUpperCase(),
          cardTitle: ((item['cardTitle'] as String?) ?? topicTitle).trim(),
          cardBullets: bullets.isEmpty
              ? const [
                  'Kiến thức dựa trên hướng dẫn y khoa chuẩn mực',
                  'Ngôn ngữ trung tính, tôn trọng và khoa học',
                  'Tham vấn bác sĩ chuyên khoa khi có triệu chứng kéo dài',
                ]
              : bullets,
          illustrationKind:
              IllustrationKind.values[i % IllustrationKind.values.length],
          scientificFigure: scientificFigure,
          aiImagePrompt: ((item['aiImagePrompt'] as String?) ??
                  'Clean academic medical journal scientific chart diagram illustrating $topicTitle, crisp white paper background, fine teal and slate ink lines, publication figure style, no cartoon, no humans')
              .trim(),
          safetyNote: ((item['safetyNote'] as String?) ??
                  'An toàn chính sách Meta • Giọng chuyên gia')
              .trim(),
          isSafe: true,
          status: PostStatus.pendingReview,
          createdAt: now,
        ),
      );
    }

    return results;
  }

  /// Generates or regenerates a publication-grade ScientificFigure (Bar,
  /// Horizontal Bar, Line Chart, or Clinical Table) grounded directly in the
  /// post's content and cited studies using `gemini-helium` (fast, reliable,
  /// works on free-tier keys, looks genuinely researched by a doctor).
  Future<ScientificFigure> generateScientificFigure({
    required ThreadPost post,
    required StudioSettings settings,
    ScientificVisualType? preferredType,
  }) async {
    final apiKey = settings.geminiApiKey.trim();
    if (apiKey.isEmpty) {
      throw Exception(
        'Vui lòng nhập Gemini API Key trong tab Kênh → Cài đặt trước.',
      );
    }

    final typeHint = preferredType != null
        ? 'BẮT BUỘC đặt "type": "${preferredType.name}".'
        : 'Tự chọn kiểu phù hợp nhất với dữ liệu trong bài trong 4 kiểu: "barChart" (cột đứng), "horizontalBar" (cột ngang xếp hạng/tỷ lệ), "lineChart" (đường diễn tiến theo thời gian/độ tuổi), hoặc "table" (bảng so sánh lâm sàng).';

    final systemInstruction = '''
Bạn là chuyên gia trực quan hóa dữ liệu y khoa (phong cách tạp chí The Lancet, NEJM, JAMA, Our World in Data).
Nhiệm vụ: Đọc bài đăng Threads y học giới tính và nguồn tham khảo kèm theo, sau đó trích xuất dữ liệu khoa học thực tế để dựng MỘT biểu đồ hoặc bảng dữ liệu sạch đẹp, khách quan, chuẩn nghiên cứu.

QUY TẮC:
1. $typeHint
2. Cung cấp CẢ "points" (3-5 điểm số liệu thực tế từ nghiên cứu hoặc định lượng lâm sàng) VÀ "tableHeaders" (2-3 cột) + "tableRows" (3 hàng ngắn gọn) để bác sĩ có thể chuyển đổi qua lại giữa dạng Biểu đồ và Bảng bất cứ lúc nào!
3. Nhãn ("label") phải cực ngắn (<= 14 ký tự) để trục X/cột ngang không bị tràn chữ.
4. Ô trong bảng ngắn gọn (<= 6 từ/ô).
5. "caption" viết IN HOA bắt đầu bằng "HÌNH • ..." hoặc "BẢNG • ...".
6. "sourceNote" ghi ngắn gọn nguồn trích dẫn (VD: "Nguồn: Waldinger et al., J Sex Med (2005)").

TRẢ VỀ DUY NHẤT 1 JSON OBJECT HỢP LỆ:
{
  "type": "barChart | horizontalBar | lineChart | table",
  "caption": "HÌNH • ...",
  "unit": "phút | % | nmol/L | ...",
  "sourceNote": "Nguồn: ...",
  "referenceLineValue": null,
  "referenceLineLabel": "",
  "points": [
    {"label": "...", "value": 3.0, "displayValue": "3,0", "highlight": false},
    {"label": "...", "value": 5.4, "displayValue": "5,4", "highlight": true},
    {"label": "...", "value": 9.2, "displayValue": "9,2", "highlight": false}
  ],
  "tableHeaders": ["Tiêu chí", "Bằng chứng", "Ghi chú"],
  "tableRows": [
    ["...", "...", "..."],
    ["...", "...", "..."],
    ["...", "...", "..."]
  ]
}
''';

    final prompt = '''
Tiêu đề thẻ: ${post.cardTitle}
Nội dung bài viết:
${post.mainText}

Nguồn & ghi chú Reply #1:
${post.reply1Text}

Hãy tạo JSON scientificFigure chuẩn khoa học cho bài viết trên.
''';

    final raw = await _callTextInteraction(
      apiKey: apiKey,
      model: settings.textModel,
      systemInstruction: systemInstruction,
      prompt: prompt,
      useGoogleSearch: false,
    );

    final decoded = _extractJsonObject(raw);
    final figure = ScientificFigure.fromJson(decoded);
    if (preferredType != null) {
      return figure.copyWith(type: preferredType);
    }
    return figure;
  }

  Future<String> refinePostText({
    required ThreadPost post,
    required String instruction,
    required StudioSettings settings,
  }) async {
    final apiKey = settings.geminiApiKey.trim();
    if (apiKey.isEmpty) {
      throw Exception('Vui lòng nhập Gemini API Key trong tab Kênh → Cài đặt trước.');
    }

    final text = await _callTextInteraction(
      apiKey: apiKey,
      model: settings.textModel,
      systemInstruction:
          'Bạn là biên tập viên y khoa chuyên viết bài Threads cho kênh ${settings.handle}. Giữ giọng chuyên gia điềm đạm, tiếng Việt chuẩn xác, độ dài tối đa 440 ký tự. Chỉ trả về nội dung bài viết đã chỉnh sửa, không giải thích thêm.',
      prompt: 'Bài gốc:\n${post.mainText}\n\nYêu cầu chỉnh sửa: $instruction',
      useGoogleSearch: false,
    );
    return text.trim();
  }

  /// Calls Gemini Nano Banana image generation using the updated Interactions
  /// API schema (using `response_format` only — removing the deprecated
  /// `response_modalities` field that caused HTTP 400).
  Future<Uint8List> generateMedicalIllustration({
    required String prompt,
    required StudioSettings settings,
  }) async {
    final apiKey = settings.geminiApiKey.trim();
    if (apiKey.isEmpty) {
      throw Exception('Vui lòng nhập Gemini API Key trong tab Kênh → Cài đặt trước.');
    }

    final scientificPrompt =
        'Clean minimalist scientific publication diagram styled like The Lancet, NEJM, or Nature Reviews. '
        'Crisp off-white editorial paper background (#FAF8F3), precise thin ink gridlines, clean geometric bars/curves/schematic nodes in deep clinical teal (#0D5C56), cool slate grey (#7B8F8B), and subtle warm ochre (#C87D3B). '
        'Subject: $prompt. '
        'Flat 2D vector publication graphic that looks hand-crafted by a medical researcher in R/ggplot2 or Adobe Illustrator. '
        'STRICTLY NO garbled text, NO glossy 3D AI art, NO cartoonish icons, NO human bodies, NO skin tones, NO explicit anatomy.';

    // Try v1 first with clean Interactions schema (NO response_modalities!)
    http.Response response = await _postImageRequest(
      url: _baseUrl,
      apiKey: apiKey,
      model: settings.imageModel,
      prompt: scientificPrompt,
      includeAspectRatio: true,
    );

    // If v1 rejects aspect_ratio or model, retry cleanly on v1beta without extra options
    if (response.statusCode == 400 || response.statusCode == 404) {
      response = await _postImageRequest(
        url: _betaBaseUrl,
        apiKey: apiKey,
        model: settings.imageModel,
        prompt: scientificPrompt,
        includeAspectRatio: false,
      );
    }

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(_friendlyApiError(response.statusCode, response.body));
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final steps = (data['steps'] as List<dynamic>?) ?? const [];
    for (final step in steps.reversed) {
      if (step is! Map<String, dynamic>) continue;
      if (step['type'] != 'model_output') continue;
      final content = (step['content'] as List<dynamic>?) ?? const [];
      for (final part in content.reversed) {
        if (part is Map<String, dynamic> &&
            part['type'] == 'image' &&
            part['data'] is String) {
          return base64Decode(part['data'] as String);
        }
      }
    }

    throw Exception(
      'Model tạo ảnh không trả về ảnh. Hãy dùng nút "AI tạo Biểu đồ/Bảng" để vẽ biểu đồ khoa học chuẩn xác ngay.',
    );
  }

  Future<http.Response> _postImageRequest({
    required String url,
    required String apiKey,
    required String model,
    required String prompt,
    required bool includeAspectRatio,
  }) {
    final body = <String, dynamic>{
      'model': model,
      'input': prompt,
      if (includeAspectRatio)
        'response_format': {
          'type': 'image',
          'aspect_ratio': '4:3',
        }
      else
        'response_format': {'type': 'image'},
    };

    return http
        .post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 90));
  }

  Future<String> _callTextInteraction({
    required String apiKey,
    required String model,
    required String systemInstruction,
    required String prompt,
    required bool useGoogleSearch,
  }) async {
    final payload = <String, dynamic>{
      'model': model,
      'system_instruction': systemInstruction,
      'input': prompt,
      'generation_config': {'temperature': 0.5},
    };
    if (useGoogleSearch) {
      payload['tools'] = [
        {'type': 'google_search'},
      ];
    }

    final response = await http
        .post(
          Uri.parse(_baseUrl),
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 120));

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(_friendlyApiError(response.statusCode, response.body));
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final steps = (decoded['steps'] as List<dynamic>?) ?? const [];
    final buffer = StringBuffer();
    for (final step in steps) {
      if (step is! Map<String, dynamic>) continue;
      if (step['type'] != 'model_output') continue;
      final content = (step['content'] as List<dynamic>?) ?? const [];
      for (final part in content) {
        if (part is Map<String, dynamic> &&
            part['type'] == 'text' &&
            part['text'] is String) {
          buffer.write(part['text'] as String);
        }
      }
    }

    final result = buffer.toString().trim();
    if (result.isEmpty) {
      throw Exception('Phản hồi từ Gemini bị rỗng. Vui lòng thử lại.');
    }
    return result;
  }

  Map<String, dynamic> _extractJsonObject(String raw) {
    var cleaned = raw.trim();
    final fenceMatch = RegExp(
      r'```(?:json)?\s*([\s\S]*?)```',
    ).firstMatch(cleaned);
    if (fenceMatch != null) {
      cleaned = fenceMatch.group(1)!.trim();
    }
    final firstBrace = cleaned.indexOf('{');
    final lastBrace = cleaned.lastIndexOf('}');
    if (firstBrace != -1 && lastBrace > firstBrace) {
      cleaned = cleaned.substring(firstBrace, lastBrace + 1);
    }
    return jsonDecode(cleaned) as Map<String, dynamic>;
  }

  String _friendlyApiError(int statusCode, String body) {
    String detail = '';
    try {
      final parsed = jsonDecode(body);
      if (parsed is Map<String, dynamic>) {
        final err = parsed['error'];
        if (err is Map<String, dynamic> && err['message'] is String) {
          detail = err['message'] as String;
        }
      }
    } catch (_) {
      // Ignore parse failure
    }
    final shortDetail = detail.length > 140
        ? '${detail.substring(0, 140)}...'
        : detail;

    if (statusCode == 400) {
      return shortDetail.isNotEmpty
          ? 'Lỗi Gemini API (400): $shortDetail'
          : 'Yêu cầu tới Gemini API chưa hợp lệ (400).';
    }
    if (statusCode == 401 || statusCode == 403) {
      return 'Gemini API Key không hợp lệ hoặc chưa mở quyền ($statusCode). ${shortDetail.isNotEmpty ? shortDetail : ""}';
    }
    if (statusCode == 429) {
      return 'Hết hạn mức miễn phí tạm thời (429). Dùng nút "AI tạo Biểu đồ/Bảng" hoặc chờ 30 giây.';
    }
    return 'Lỗi Gemini API ($statusCode): ${shortDetail.isNotEmpty ? shortDetail : body.substring(0, body.length.clamp(0, 120))}';
  }
}
