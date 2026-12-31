import '../../domain/models/app_models.dart';

class SeedData {
  static const List<Map<String, String>> suggestedTopics = [
    {
      'category': 'Nội tiết & Sinh lý',
      'title': 'Giấc ngủ, Nhịp sinh học & Suy giảm Testosterone ở nam giới trẻ',
    },
    {
      'category': 'Phòng ngừa STIs',
      'title': 'HPV ở cả nam và nữ: Cơ chế lây nhiễm, tầm soát & vắc-xin dự phòng',
    },
    {
      'category': 'Sức khỏe sinh sản nữ',
      'title': 'Hội chứng buồng trứng đa nang (PCOS) & Ảnh hưởng tới nội tiết – ham muốn',
    },
    {
      'category': 'Tâm lý tình dục',
      'title': 'Lo âu hiệu suất (Performance Anxiety) & Rối loạn cương dương do tâm lý',
    },
    {
      'category': 'Giải mã hiểu lầm',
      'title': 'Thực phẩm chức năng tăng cường sinh lý: Ranh giới khoa học & rủi ro',
    },
    {
      'category': 'Sức khỏe nam khoa',
      'title': 'Xuất tinh sớm: Phân biệt nguyên phát – thứ phát và hướng tiếp cận chuẩn EAU',
    },
    {
      'category': 'Tránh thai hiện đại',
      'title': 'Thuốc tránh thai hằng ngày & khẩn cấp: Những hiểu lầm phổ biến nhất',
    },
    {
      'category': 'Mãn dục & Tiền mãn kinh',
      'title': 'Thay đổi sinh lý tuổi tiền mãn kinh & Vai trò của liệu pháp nội tiết',
    },
  ];

  static ({List<TopicBatch> topics, List<ThreadPost> posts}) createInitialData() {
    final now = DateTime.now();
    final baseToday22 = DateTime(now.year, now.month, now.day, 22, 0);
    final firstSlot = now.isAfter(baseToday22)
        ? baseToday22.add(const Duration(days: 1))
        : baseToday22;

    const topicId = 'seed-topic-circadian-testosterone';
    const topicTitle = 'Giấc ngủ, Nhịp sinh học & Sức khỏe Sinh lý';

    final topics = [
      TopicBatch(
        id: topicId,
        title: topicTitle,
        category: 'Nội tiết & Sinh lý',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    ];

    const disclaimer =
        'Lưu ý: Thông tin mang tính giáo dục y khoa, không thay thế việc thăm khám và chẩn đoán trực tiếp của bác sĩ chuyên khoa.';

    final posts = [
      ThreadPost(
        id: 'seed-post-0',
        topicId: topicId,
        topicTitle: topicTitle,
        batchIndex: 1,
        format: PostFormat.mechanism,
        mainText:
            'Phần lớn lượng Testosterone tự nhiên trong ngày không được tổng hợp khi bạn tỉnh táo, mà diễn ra trong các chu kỳ giấc ngủ sâu (REM) vào ban đêm.\n\nNồng độ hormone đạt đỉnh vào khoảng 6:00–8:00 sáng. Duy trì ngủ đủ 7–8 giờ đều đặn chính là nền tảng nội tiết bền vững nhất trước khi nghĩ tới bất kỳ giải pháp nào khác.',
        reply1Text:
            '📚 Nguồn tham khảo:\n• Leproult R, Van Cauter E. Effect of 1 Week of Sleep Restriction on Testosterone Levels in Young Healthy Men (JAMA).\n• EAU Guidelines on Sexual and Reproductive Health.\n\n$disclaimer',
        citations: const [
          Citation(
            title: 'Effect of 1 Week of Sleep Restriction on Testosterone Levels',
            source: 'JAMA / PubMed',
            url: 'https://pubmed.ncbi.nlm.nih.gov/21632481/',
          ),
          Citation(
            title: 'EAU Guidelines on Sexual and Reproductive Health',
            source: 'European Association of Urology',
            url: 'https://uroweb.org/guidelines/sexual-and-reproductive-health',
          ),
        ],
        cardTemplate: CardTemplate.editorial,
        cardBadge: 'Y HỌC GIỚI TÍNH • NỘI TIẾT',
        cardTitle: 'Giấc ngủ sâu quyết định nồng độ Testosterone buổi sáng',
        cardBullets: const [
          'Đỉnh sản sinh tự nhiên diễn ra trong giấc ngủ sâu REM',
          'Thiếu ngủ 5 giờ/đêm làm giảm 10–15% chỉ sau 1 tuần',
          'Duy trì 7–8 giờ ngủ đều đặn để ổn định nhịp nội tiết',
        ],
        illustrationKind: IllustrationKind.circadian,
        scientificFigure: const ScientificFigure(
          type: ScientificVisualType.lineChart,
          caption: 'HÌNH 1 • DAO ĐỘNG TESTOSTERONE TRONG NGÀY',
          unit: 'nmol/L',
          sourceNote: 'Mô phỏng sinh lý nhịp ngày-đêm • EAU / Endocrine Society',
          points: [
            ChartDataPoint(label: '07:00', value: 22.4, displayValue: '22.4', highlight: true),
            ChartDataPoint(label: '10:00', value: 19.6, displayValue: '19.6'),
            ChartDataPoint(label: '14:00', value: 16.5, displayValue: '16.5'),
            ChartDataPoint(label: '18:00', value: 14.8, displayValue: '14.8'),
            ChartDataPoint(label: '22:00', value: 15.9, displayValue: '15.9'),
          ],
        ),
        aiImagePrompt:
            'Academic scientific publication line graph showing diurnal testosterone rhythm from 07:00 peak to 18:00 trough, minimalist clean white paper background, thin deep teal curve, grid lines, The Lancet / NEJM editorial chart style',
        safetyNote: 'An toàn chính sách Meta • Thuật ngữ y khoa chuẩn',
        status: PostStatus.published,
        scheduledAt: now.subtract(const Duration(days: 3)),
        publishedAt: DateTime(
          now.subtract(const Duration(days: 3)).year,
          now.subtract(const Duration(days: 3)).month,
          now.subtract(const Duration(days: 3)).day,
          22,
          2,
        ),
        createdAt: now.subtract(const Duration(days: 4)),
      ),

      ThreadPost(
        id: 'seed-post-1',
        topicId: topicId,
        topicTitle: topicTitle,
        batchIndex: 2,
        format: PostFormat.mythFact,
        mainText:
            'Hiểu lầm phổ biến: "Thức khuya cả tuần, cuối tuần ngủ bù là hồi phục lại sinh lý bình thường."\n\nThực tế y khoa: Nhịp sinh học trục hạ đồi – tuyến yên – tuyến sinh dục cần sự ổn định mỗi ngày. Ngủ bù cuối tuần cải thiện cảm giác mệt mỏi tạm thời, nhưng không khôi phục hoàn toàn độ nhạy nội tiết nếu thiếu ngủ kéo dài.',
        reply1Text:
            '📚 Nguồn tham khảo:\n• Depner CM et al. Ad libitum Weekend Recovery Sleep Fails to Prevent Metabolic Dysregulation (Current Biology).\n• Sleep Foundation & Endocrine Society Clinical Practice.\n\n$disclaimer',
        citations: const [
          Citation(
            title: 'Weekend Recovery Sleep & Circadian Misalignment',
            source: 'Current Biology / PubMed',
            url: 'https://pubmed.ncbi.nlm.nih.gov/30827911/',
          ),
        ],
        cardTemplate: CardTemplate.mythVsFact,
        cardBadge: 'GIẢI MÃ HIỂU LẦM',
        cardTitle: 'Ngủ bù cuối tuần có hồi phục lại nội tiết sinh lý?',
        cardBullets: const [
          'Hiểu lầm: Ngủ bù Thứ 7 – Chủ nhật sẽ bù đủ hormone đã thiếu',
          'Sự thật: Trục nội tiết cần khung giờ ngủ ổn định hằng ngày',
          'Khuyến nghị: Giữ giờ đi ngủ lệch không quá 45–60 phút',
        ],
        illustrationKind: IllustrationKind.hormone,
        scientificFigure: const ScientificFigure(
          type: ScientificVisualType.table,
          caption: 'BẢNG 1 • SO SÁNH NGỦ ĐỀU ĐẶN VS. NGỦ BÙ CUỐI TUẦN',
          sourceNote: 'Tổng hợp từ Depner et al., Current Biology (2019)',
          tableHeaders: ['Chỉ số sinh học', 'Ngủ đều 7–8h', 'Ngủ bù cuối tuần'],
          tableRows: [
            ['Nhịp đồng hồ sinh học', 'Ổn định', 'Lệch pha (Jetlag)'],
            ['Độ nhạy Insulin', 'Bình thường', 'Giảm 13–27%'],
            ['Phục hồi trục nội tiết', 'Tối ưu', 'Không hoàn toàn'],
          ],
        ),
        aiImagePrompt:
            'Clean academic scientific comparison chart showing regular sleep vs weekend catch-up sleep circadian alignment, minimalist medical journal style, white background, teal and slate ink lines',
        safetyNote: 'An toàn chính sách Meta • Giọng chuyên gia trung tính',
        status: PostStatus.scheduled,
        scheduledAt: firstSlot,
        createdAt: now.subtract(const Duration(days: 3)),
      ),

      ThreadPost(
        id: 'seed-post-2',
        topicId: topicId,
        topicTitle: topicTitle,
        batchIndex: 3,
        format: PostFormat.redFlag,
        mainText:
            'Ngủ ngáy to kèm ngừng thở ngắn ban đêm (OSA) là yếu tố nguy cơ thầm lặng thường bị bỏ qua ở người giảm ham muốn hoặc rối loạn cương.\n\nTình trạng thiếu oxy ngắt quãng làm tăng stress oxy hóa mạch máu và giảm tổng hợp hormone ban đêm. Nếu sáng dậy luôn mệt rã rời dù ngủ đủ giờ, nên tầm soát ngưng thở khi ngủ.',
        reply1Text:
            '📚 Nguồn tham khảo:\n• Cho JW, Duffy JF. Sleep, Sleep Disorders, and Sexual Dysfunction (World Journal of Men\'s Health).\n• American Academy of Sleep Medicine (AASM).\n\n$disclaimer',
        citations: const [
          Citation(
            title: 'Sleep, Sleep Disorders, and Sexual Dysfunction',
            source: 'World J Mens Health / PMC',
            url: 'https://pubmed.ncbi.nlm.nih.gov/30079640/',
          ),
        ],
        cardTemplate: CardTemplate.nightTeal,
        cardBadge: 'KHI NÀO CẦN KHÁM',
        cardTitle: 'Ngưng thở khi ngủ (OSA) & Sức khỏe mạch máu sinh lý',
        cardBullets: const [
          'Thiếu oxy ban đêm làm tổn thương nội mô vi mạch máu',
          'Dấu hiệu: Ngáy to, khô miệng, buồn ngủ ban ngày bất thường',
          'Điều trị OSA giúp cải thiện rõ rệt cả năng lượng và sinh lý',
        ],
        illustrationKind: IllustrationKind.vascular,
        scientificFigure: const ScientificFigure(
          type: ScientificVisualType.horizontalBar,
          caption: 'HÌNH 2 • TỶ LỆ GHI NHẬN RỐI LOẠN CƯƠNG Ở NHÓM OSA',
          unit: '%',
          sourceNote: 'Tổng hợp lâm sàng • World J Mens Health / AASM',
          points: [
            ChartDataPoint(label: 'Nhóm không OSA', value: 24, displayValue: '24%'),
            ChartDataPoint(label: 'OSA mức độ nhẹ', value: 42, displayValue: '42%'),
            ChartDataPoint(label: 'OSA mức độ vừa', value: 56, displayValue: '56%'),
            ChartDataPoint(label: 'OSA mức độ nặng', value: 69, displayValue: '69%', highlight: true),
          ],
        ),
        aiImagePrompt:
            'Scientific medical journal horizontal bar chart illustrating correlation between obstructive sleep apnea severity and vascular dysfunction, crisp minimalist diagram on clean white background, deep teal bars',
        safetyNote: 'An toàn chính sách Meta • Có định hướng thăm khám',
        status: PostStatus.scheduled,
        scheduledAt: firstSlot.add(const Duration(days: 3)),
        createdAt: now.subtract(const Duration(days: 3)),
      ),

      ThreadPost(
        id: 'seed-post-3',
        topicId: topicId,
        topicTitle: topicTitle,
        batchIndex: 4,
        format: PostFormat.lifestyle,
        mainText:
            'Ánh sáng xanh từ điện thoại lúc 23:00–01:00 không chỉ làm chậm tiết Melatonin mà còn kéo tụt chất lượng giấc ngủ sâu.\n\nMột thói quen nhỏ dễ duy trì: hạ độ sáng màn hình sau 21:30, tránh caffeine sau 14:00 và tiếp xúc ánh sáng mặt trời 10 phút ngay khi thức dậy để "đặt lại" đồng hồ sinh học mỗi ngày.',
        reply1Text:
            '📚 Nguồn tham khảo:\n• Harvard Health Publishing: Blue light has a dark side.\n• National Sleep Foundation Clinical Recommendations.\n\n$disclaimer',
        citations: const [
          Citation(
            title: 'Circadian Timing and Light Exposure Guidelines',
            source: 'Harvard Health / Sleep Foundation',
            url: 'https://www.health.harvard.edu/staying-healthy/blue-light-has-a-dark-side',
          ),
        ],
        cardTemplate: CardTemplate.editorial,
        cardBadge: 'LỐI SỐNG & DỰ PHÒNG',
        cardTitle: '3 thói quen bảo vệ đồng hồ sinh học & nội tiết mỗi tối',
        cardBullets: const [
          'Ngừng caffeine sau 14:00 để bảo vệ giấc ngủ sóng chậm',
          'Giảm ánh sáng xanh 45–60 phút trước giờ đi ngủ',
          'Đón ánh sáng tự nhiên 10 phút buổi sáng để neo nhịp sinh học',
        ],
        illustrationKind: IllustrationKind.wellness,
        scientificFigure: const ScientificFigure(
          type: ScientificVisualType.barChart,
          caption: 'HÌNH 3 • MỨC GIẢM TESTOSTERONE KHI NGỦ THIẾU (1 TUẦN)',
          unit: '%',
          sourceNote: 'Leproult & Van Cauter, JAMA (2011)',
          referenceLineValue: 100,
          referenceLineLabel: 'Mốc nền (8h/đêm)',
          points: [
            ChartDataPoint(label: 'Ngủ 8h', value: 100, displayValue: '100%'),
            ChartDataPoint(label: 'Ngủ 6h', value: 93, displayValue: '93%'),
            ChartDataPoint(label: 'Ngủ 5h', value: 86, displayValue: '86%', highlight: true),
            ChartDataPoint(label: 'Ngủ <4h', value: 78, displayValue: '78%'),
          ],
        ),
        aiImagePrompt:
            'Clean scientific journal bar chart comparing daytime testosterone percentage across 8h, 6h, 5h, and <4h sleep duration, white paper background, teal and warm grey bars, academic typography',
        safetyNote: 'An toàn chính sách Meta • Nội dung giáo dục lối sống',
        status: PostStatus.scheduled,
        scheduledAt: firstSlot.add(const Duration(days: 6)),
        createdAt: now.subtract(const Duration(days: 3)),
      ),

      ThreadPost(
        id: 'seed-post-4',
        topicId: topicId,
        topicTitle: topicTitle,
        batchIndex: 5,
        format: PostFormat.mechanism,
        mainText:
            'Tại sao stress kéo dài lại "tắt" ham muốn rất nhanh? Câu trả lời nằm ở mối quan hệ đối kháng giữa Cortisol và trục nội tiết sinh sản.\n\nKhi cơ thể liên tục trong trạng thái căng thẳng, Cortisol tăng cao sẽ ức chế tín hiệu GnRH từ vùng hạ đồi — cơ chế tiến hóa ưu tiên sinh tồn thay vì sinh sản.',
        reply1Text:
            '📚 Nguồn tham khảo:\n• Whirledge S, Cidlowski JA. Glucocorticoids, Stress, and Fertility (Minerva Endocrinologica / PMC).\n• ISSM (International Society for Sexual Medicine).\n\n$disclaimer',
        citations: const [
          Citation(
            title: 'Glucocorticoids, Stress, and Fertility',
            source: 'PubMed Central (PMC)',
            url: 'https://pubmed.ncbi.nlm.nih.gov/20595939/',
          ),
        ],
        cardTemplate: CardTemplate.editorial,
        cardBadge: 'CƠ CHẾ SINH LÝ',
        cardTitle: 'Vì sao stress kéo dài làm suy giảm ham muốn sinh lý?',
        cardBullets: const [
          'Cortisol tăng mạn tính ức chế trực tiếp trục hạ đồi – tuyến yên',
          'Não bộ ưu tiên chế độ "sinh tồn" thay vì đáp ứng tình dục',
          'Quản lý stress và giấc ngủ giúp phục hồi cân bằng tự nhiên',
        ],
        illustrationKind: IllustrationKind.mindBalance,
        scientificFigure: const ScientificFigure(
          type: ScientificVisualType.table,
          caption: 'BẢNG 2 • TÁC ĐỘNG ĐỐI KHÁNG CORTISOL – TRỤC HPG',
          sourceNote: 'Whirledge & Cidlowski, PMC / ISSM',
          tableHeaders: ['Tầng điều hòa', 'Tác động Cortisol cao', 'Hệ quả lâm sàng'],
          tableRows: [
            ['Hạ đồi', 'Ức chế xung GnRH', 'Giảm tín hiệu khởi phát'],
            ['Tuyến yên', 'Giảm tiết LH / FSH', 'Giảm kích thích tuyến'],
            ['Tuyến sinh dục', 'Giảm tổng hợp steroid', 'Suy giảm ham muốn'],
          ],
        ),
        aiImagePrompt:
            'Clean academic physiology pathway diagram of HPA cortisol axis inhibiting HPG reproductive axis, monochrome clinical teal vector boxes and arrows on white background, journal figure style',
        safetyNote: 'An toàn chính sách Meta • Giọng chuyên gia',
        status: PostStatus.pendingReview,
        createdAt: now.subtract(const Duration(days: 2)),
      ),

      ThreadPost(
        id: 'seed-post-5',
        topicId: topicId,
        topicTitle: topicTitle,
        batchIndex: 6,
        format: PostFormat.mythFact,
        mainText:
            'Hiểu lầm: "Xét nghiệm Testosterone vào bất kỳ giờ nào trong ngày cũng cho kết quả như nhau."\n\nThực tế lâm sàng: Nồng độ Testosterone buổi chiều có thể thấp hơn buổi sáng tới 20–30% ở người trẻ. Hướng dẫn quốc tế khuyến cáo lấy máu xét nghiệm lúc đói từ 7:00–10:00 sáng và lặp lại ít nhất 2 lần trước khi kết luận.',
        reply1Text:
            '📚 Nguồn tham khảo:\n• Bhasin S et al. Testosterone Therapy in Men With Hypogonadism: An Endocrine Society Clinical Practice Guideline.\n• AUA Evaluation and Management of Testosterone Deficiency.\n\n$disclaimer',
        citations: const [
          Citation(
            title: 'Endocrine Society Clinical Practice Guideline: Hypogonadism',
            source: 'JCEM / Endocrine Society',
            url: 'https://pubmed.ncbi.nlm.nih.gov/29562364/',
          ),
        ],
        cardTemplate: CardTemplate.mythVsFact,
        cardBadge: 'CHUẨN LÂM SÀNG',
        cardTitle: 'Lấy máu xét nghiệm Testosterone lúc mấy giờ mới chuẩn?',
        cardBullets: const [
          'Hiểu lầm: Xét nghiệm buổi chiều vẫn phản ánh đúng nồng độ nền',
          'Sự thật: Chiều có thể giảm 20–30% theo dao động sinh học',
          'Chuẩn khám: Lấy máu lúc đói 7:00–10:00 sáng, lặp lại 2 lần',
        ],
        illustrationKind: IllustrationKind.clinicalCheck,
        scientificFigure: const ScientificFigure(
          type: ScientificVisualType.barChart,
          caption: 'HÌNH 4 • CHÊNH LỆCH KẾT QUẢ XÉT NGHIỆM THEO GIỜ LẤY MÁU',
          unit: '%',
          sourceNote: 'Endocrine Society Clinical Practice Guideline (JCEM)',
          points: [
            ChartDataPoint(label: '07–09h', value: 100, displayValue: '100%', highlight: true),
            ChartDataPoint(label: '10–12h', value: 89, displayValue: '89%'),
            ChartDataPoint(label: '14–16h', value: 76, displayValue: '76%'),
            ChartDataPoint(label: '17–19h', value: 71, displayValue: '71%'),
          ],
        ),
        aiImagePrompt:
            'Scientific publication bar chart comparing serum testosterone measurement accuracy across morning 07-09h vs afternoon 14-19h sampling times, crisp white background, clinical teal bars',
        safetyNote: 'An toàn chính sách Meta • Trích dẫn chuẩn Endocrine Society',
        status: PostStatus.pendingReview,
        createdAt: now.subtract(const Duration(days: 2)),
      ),

      ThreadPost(
        id: 'seed-post-6',
        topicId: topicId,
        topicTitle: topicTitle,
        batchIndex: 7,
        format: PostFormat.psychology,
        mainText:
            'Ở nữ giới, sự mệt mỏi do thiếu ngủ tác động mạnh nhất tới giai đoạn khởi phát ham muốn và đáp ứng bôi trơn tự nhiên.\n\nNghiên cứu theo dõi trên tạp chí Journal of Sexual Medicine ghi nhận: cứ ngủ thêm 1 giờ chất lượng mỗi đêm có liên quan tới mức tăng 14% xác suất hài lòng trong đời sống vợ chồng ngày hôm sau.',
        reply1Text:
            '📚 Nguồn tham khảo:\n• Kalmbach DA et al. The Impact of Sleep on Female Sexual Response and Behavior (The Journal of Sexual Medicine).\n\n$disclaimer',
        citations: const [
          Citation(
            title: 'The Impact of Sleep on Female Sexual Response and Behavior',
            source: 'Journal of Sexual Medicine / PubMed',
            url: 'https://pubmed.ncbi.nlm.nih.gov/25772315/',
          ),
        ],
        cardTemplate: CardTemplate.nightTeal,
        cardBadge: 'SỨC KHỎE NỮ GIỚI',
        cardTitle: 'Giấc ngủ ảnh hưởng thế nào đến đáp ứng sinh lý nữ?',
        cardBullets: const [
          'Thiếu ngủ làm giảm rõ rệt khởi phát ham muốn và độ tập trung',
          'Thêm 1 giờ ngủ chất lượng gắn với mức cải thiện 14% hài lòng',
          'Chăm sóc giấc ngủ là nền tảng quan trọng của sức khỏe nữ giới',
        ],
        illustrationKind: IllustrationKind.cellCycle,
        scientificFigure: const ScientificFigure(
          type: ScientificVisualType.lineChart,
          caption: 'HÌNH 5 • MỐI LIÊN HỆ THỜI LƯỢNG NGỦ & MỨC ĐỘ HÀI LÒNG',
          unit: 'điểm',
          sourceNote: 'Kalmbach DA et al., J Sex Med (2015)',
          points: [
            ChartDataPoint(label: '5 giờ', value: 52, displayValue: '52'),
            ChartDataPoint(label: '6 giờ', value: 64, displayValue: '64'),
            ChartDataPoint(label: '7 giờ', value: 76, displayValue: '76'),
            ChartDataPoint(label: '8 giờ', value: 88, displayValue: '88', highlight: true),
          ],
        ),
        aiImagePrompt:
            'Minimalist medical research line plot showing positive association between nightly sleep duration (5h to 8h) and female sexual wellbeing index, clean journal chart style, teal line on off-white grid',
        safetyNote: 'An toàn chính sách Meta • Ngôn ngữ khoa học lịch sự',
        status: PostStatus.pendingReview,
        createdAt: now.subtract(const Duration(days: 2)),
      ),

      ThreadPost(
        id: 'seed-post-7',
        topicId: topicId,
        topicTitle: topicTitle,
        batchIndex: 8,
        format: PostFormat.redFlag,
        mainText:
            'Rượu bia buổi tối có thể giúp bạn thấy buồn ngủ nhanh hơn, nhưng thực chất lại phá vỡ cấu trúc giấc ngủ REM nửa sau của đêm.\n\nHệ quả kép: vừa làm giảm chất lượng phục hồi nội tiết, vừa gây ức chế dẫn truyền thần kinh tạm thời. Đừng nhầm lẫn giữa "dễ thiếp đi" và "ngủ sâu phục hồi".',
        reply1Text:
            '📚 Nguồn tham khảo:\n• Ebrahim IO et al. Alcohol and Sleep I: Effects on Normal Sleep (Alcoholism: Clinical and Experimental Research).\n• WHO Guidelines on Alcohol and Health.\n\n$disclaimer',
        citations: const [
          Citation(
            title: 'Alcohol and Sleep: Effects on Normal Sleep Architecture',
            source: 'PubMed',
            url: 'https://pubmed.ncbi.nlm.nih.gov/23347102/',
          ),
        ],
        cardTemplate: CardTemplate.editorial,
        cardBadge: 'DỰ PHÒNG LÂM SÀNG',
        cardTitle: 'Rượu bia buổi tối: Dễ ngủ hơn hay đang phá giấc ngủ sâu?',
        cardBullets: const [
          'Gây buồn ngủ nhanh nhưng phân mảnh mạnh giấc ngủ REM',
          'Làm giảm phục hồi nội tiết và tăng tỉnh giấc giữa đêm',
          'Tránh đồ uống có cồn ít nhất 3–4 giờ trước khi đi ngủ',
        ],
        illustrationKind: IllustrationKind.shield,
        scientificFigure: const ScientificFigure(
          type: ScientificVisualType.horizontalBar,
          caption: 'HÌNH 6 • TỶ LỆ GIẤC NGỦ REM THEO MỨC CỒN BUỔI TỐI',
          unit: '%',
          sourceNote: 'Ebrahim IO et al., Alcohol Clin Exp Res',
          points: [
            ChartDataPoint(label: 'Không uống cồn', value: 24, displayValue: '24%', highlight: true),
            ChartDataPoint(label: 'Mức nhẹ (1 đơn vị)', value: 20, displayValue: '20%'),
            ChartDataPoint(label: 'Mức vừa (2–3 đv)', value: 15, displayValue: '15%'),
            ChartDataPoint(label: 'Mức nhiều (>4 đv)', value: 9, displayValue: '9%'),
          ],
        ),
        aiImagePrompt:
            'Scientific journal horizontal bar chart showing REM sleep percentage reduction across evening alcohol intake levels, clean white paper layout, deep teal and slate grey bars',
        safetyNote: 'An toàn chính sách Meta • Trung tính, khách quan',
        status: PostStatus.pendingReview,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ];

    return (topics: topics, posts: posts);
  }
}
