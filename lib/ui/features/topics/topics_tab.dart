import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../data/services/seed_data.dart';
import '../../core/app_theme.dart';
import '../../core/publish_assistant_sheet.dart';
import '../../view_models/studio_view_model.dart';

class TopicsTab extends StatefulWidget {
  const TopicsTab({
    super.key,
    required this.viewModel,
    required this.onGoToReview,
    required this.onGoToSettings,
  });

  final StudioViewModel viewModel;
  final VoidCallback onGoToReview;
  final VoidCallback onGoToSettings;

  @override
  State<TopicsTab> createState() => _TopicsTabState();
}

class _TopicsTabState extends State<TopicsTab> {
  final _topicController = TextEditingController();
  String _selectedCategory = 'Nội tiết & Sinh lý';
  int _postCount = 10;

  static const _categories = [
    'Nội tiết & Sinh lý',
    'Phòng ngừa STIs',
    'Sức khỏe sinh sản nữ',
    'Tâm lý tình dục',
    'Giải mã hiểu lầm',
    'Sức khỏe nam khoa',
    'Tránh thai hiện đại',
  ];

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _startGeneration() async {
    final topic = _topicController.text.trim();
    if (topic.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hãy nhập hoặc chạm vào một chủ đề gợi ý trước nhé.'),
        ),
      );
      return;
    }

    if (!widget.viewModel.settings.hasGeminiKey) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Bạn chưa dán Gemini API Key. Chạm Cài đặt để nhập khóa miễn phí!',
          ),
          action: SnackBarAction(
            label: 'Cài đặt',
            textColor: const Color(0xFFF3C583),
            onPressed: widget.onGoToSettings,
          ),
        ),
      );
      return;
    }

    try {
      final count = await widget.viewModel.generateTopicBatch(
        title: topic,
        category: _selectedCategory,
        count: _postCount,
      );
      if (!mounted) return;
      _topicController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'AI đã biên soạn xong $count bài + Infographic cho chủ đề mới!',
          ),
          action: SnackBarAction(
            label: 'Duyệt ngay',
            textColor: const Color(0xFFF3C583),
            onPressed: widget.onGoToReview,
          ),
        ),
      );
      widget.onGoToReview();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final nextPost = vm.nextUpcomingPost;
    final settings = vm.settings;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 112),
      children: [
        // Editorial Signature Hero Banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.22),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFFF3C583),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.handle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        Text(
                          '${settings.authorFooter} • ${settings.formattedTime} mỗi ${settings.intervalDays} ngày',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.80),
                            fontSize: 12.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _HeroMetric(
                    value: '${vm.pendingReviewPosts.length}',
                    label: 'Chờ duyệt',
                  ),
                  const SizedBox(width: 10),
                  _HeroMetric(
                    value: '${vm.activeScheduledPosts.length}',
                    label: 'Đã lên lịch',
                  ),
                  const SizedBox(width: 10),
                  _HeroMetric(
                    value: '${vm.coverageDays} ngày',
                    label: 'Độ phủ lịch',
                  ),
                ],
              ),
              if (nextPost != null && nextPost.scheduledAt != null) ...[
                const SizedBox(height: 14),
                InkWell(
                  onTap: () => PublishAssistantSheet.show(
                    context,
                    post: nextPost,
                    viewModel: vm,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          color: Color(0xFFF3C583),
                          size: 19,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kế tiếp: ${DateFormat('dd/MM • HH:mm').format(nextPost.scheduledAt!)}',
                                style: const TextStyle(
                                  color: Color(0xFFF3C583),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                nextPost.cardTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Đăng ngay',
                            style: TextStyle(
                              color: AppColors.primaryDark,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Topic Composer Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Chủ đề muốn tìm hiểu & viết bài',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: settings.hasGeminiKey
                          ? AppColors.sageTint
                          : AppColors.amberTint,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      settings.hasGeminiKey ? 'Gemini sẵn sàng' : 'Chưa gắn Key',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: settings.hasGeminiKey
                            ? AppColors.primary
                            : AppColors.amber,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _topicController,
                maxLines: 2,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  hintText:
                      'VD: Hội chứng buồng trứng đa nang, HPV ở nam giới, rối loạn cương do tâm lý...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final selected = cat == _selectedCategory;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surfaceSoft,
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12.2,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : AppColors.inkSecondary,
                      ),
                      showCheckmark: false,
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    'Số lượng bài mỗi lô:',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  const Spacer(),
                  for (final count in [5, 10]) ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: InkWell(
                        onTap: () => setState(() => _postCount = count),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _postCount == count
                                ? AppColors.sageTint
                                : AppColors.surfaceSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _postCount == count
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: Text(
                            '$count bài (${count * settings.intervalDays} ngày)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _postCount == count
                                  ? AppColors.primary
                                  : AppColors.inkMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              if (vm.isGeneratingBatch)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.sageTint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.sageBorder),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          vm.generationStatus,
                          style: const TextStyle(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                FilledButton.icon(
                  onPressed: _startGeneration,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  icon: const Icon(Icons.auto_awesome_rounded, size: 19),
                  label: Text('AI Nghiên cứu & Viết $_postCount bài + Infographic'),
                ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // Curated Clinical Topic Ideas
        Row(
          children: [
            Text(
              'Gợi ý chủ đề Y học Giới tính',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              'Chạm để chọn',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final item in SeedData.suggestedTopics)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () {
                setState(() {
                  _topicController.text = item['title']!;
                  if (_categories.contains(item['category'])) {
                    _selectedCategory = item['category']!;
                  }
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Đã điền chủ đề vào ô trên — bấm nút xanh để AI viết bài!',
                    ),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.sageTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.biotech_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['category']!.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item['title']!,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.north_west_rounded,
                      color: AppColors.inkMuted,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.76),
                fontSize: 11.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
