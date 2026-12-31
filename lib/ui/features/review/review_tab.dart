import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/services/gallery_saver_service.dart';
import '../../../domain/models/app_models.dart';
import '../../core/app_theme.dart';
import '../../core/card_palette_spec.dart';
import '../../core/infographic_card.dart';
import '../../core/post_editor_sheet.dart';
import '../../core/publish_assistant_sheet.dart';
import '../../view_models/studio_view_model.dart';

class ReviewTab extends StatefulWidget {
  const ReviewTab({
    super.key,
    required this.viewModel,
    required this.onGoToTopics,
  });

  final StudioViewModel viewModel;
  final VoidCallback onGoToTopics;

  @override
  State<ReviewTab> createState() => _ReviewTabState();
}

class _ReviewTabState extends State<ReviewTab> {
  final GlobalKey _reviewCardKey = GlobalKey();
  int _currentIndex = 0;
  bool _savingCardImage = false;

  Future<void> _downloadCardImage(ThreadPost post) async {
    setState(() => _savingCardImage = true);
    try {
      final bytes = await InfographicCard.capturePng(
        _reviewCardKey,
        pixelRatio: 3.5,
      );
      await GallerySaverService.savePngToGallery(bytes, postId: post.id);
      await HapticFeedback.mediumImpact();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã tải ảnh thẻ về Thư viện ảnh (album Pictures/BSNgoc_Threads)!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể tải ảnh về máy: $e')),
      );
    } finally {
      if (mounted) setState(() => _savingCardImage = false);
    }
  }

  void _openEditDialog(ThreadPost post) {
    PostAndFigureEditorSheet.show(
      context,
      post: post,
      onSave: (updated) => widget.viewModel.updatePost(updated),
    );
  }

  Future<void> _refineWithAi(ThreadPost post, String instruction) async {
    try {
      await widget.viewModel.refinePostWithAi(post.id, instruction);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('AI đã tinh chỉnh lại bài viết!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _generateScientificFigure(
    ThreadPost post, {
    ScientificVisualType? preferredType,
  }) async {
    try {
      await widget.viewModel.generateScientificFigureForPost(
        post.id,
        preferredType: preferredType,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã dựng xong Biểu đồ / Bảng khoa học chuẩn nghiên cứu từ bài viết!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _generateAiImage(ThreadPost post) async {
    try {
      await widget.viewModel.generateAiIllustrationForPost(post.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã vẽ xong ảnh khoa học AI cho thẻ!')),
      );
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
    final pending = vm.pendingReviewPosts;

    if (pending.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.sageTint,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.task_alt_rounded,
                  color: AppColors.primary,
                  size: 36,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Đã duyệt sạch hàng chờ!',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Tất cả bài nháp đã được xếp lịch 22:00 hoặc xử lý. Chọn thêm chủ đề mới để AI viết tiếp 10 bài.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: widget.onGoToTopics,
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: const Text('Chọn chủ đề mới'),
              ),
            ],
          ),
        ),
      );
    }

    if (_currentIndex >= pending.length) {
      _currentIndex = pending.length - 1;
    }
    final post = pending[_currentIndex];
    final isOverLimit = post.utf8Length > 500;
    final isGeneratingImg = vm.generatingIllustrationPostId == post.id;
    final isGeneratingFig = vm.generatingFigurePostId == post.id;
    final isRefining = vm.refiningPostId == post.id;
    final activeFigType = post.effectiveFigure.type;
    final activePalette = post.effectivePalette;
    final showingAiPhoto =
        post.aiImagePath != null && post.aiImagePath!.isNotEmpty;

    return Column(
      children: [
        // Compact Review Desk Header
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bàn Duyệt Bài',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    'Bài ${_currentIndex + 1} / ${pending.length} • ${post.format.label}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              IconButton.outlined(
                onPressed: _currentIndex > 0
                    ? () => setState(() => _currentIndex--)
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              const SizedBox(width: 6),
              IconButton.outlined(
                onPressed: _currentIndex < pending.length - 1
                    ? () => setState(() => _currentIndex++)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
            children: [
              // Threads Main Post Preview Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.heroGradient,
                          ),
                          child: const Text(
                            'BN',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    vm.settings.handle,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 15,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ),
                              Text(
                                post.topicTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Đăng thử ngay',
                          onPressed: () => PublishAssistantSheet.show(
                            context,
                            post: post,
                            viewModel: vm,
                          ),
                          icon: const Icon(
                            Icons.send_outlined,
                            size: 20,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      post.mainText,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 14.8,
                        height: 1.56,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isOverLimit
                                ? AppColors.dangerTint
                                : AppColors.sageTint,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            '${post.charLength} ký tự (${post.utf8Length}/500 UTF-8)',
                            style: TextStyle(
                              fontSize: 11.2,
                              fontWeight: FontWeight.w700,
                              color: isOverLimit
                                  ? AppColors.danger
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (isRefining)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _QuickChip(
                            icon: Icons.short_text_rounded,
                            label: 'Viết ngắn gọn hơn',
                            onTap: isRefining
                                ? null
                                : () => _refineWithAi(
                                    post,
                                    'Rút ngắn cô đọng dưới 400 ký tự, giữ nguyên giá trị y khoa.',
                                  ),
                          ),
                          const SizedBox(width: 8),
                          _QuickChip(
                            icon: Icons.school_outlined,
                            label: 'Học thuật hơn',
                            onTap: isRefining
                                ? null
                                : () => _refineWithAi(
                                    post,
                                    'Chỉnh giọng văn chuẩn chuyên gia y khoa, sắc nét và khách quan hơn.',
                                  ),
                          ),
                          const SizedBox(width: 8),
                          _QuickChip(
                            icon: Icons.bolt_rounded,
                            label: 'Đổi câu mở đầu',
                            onTap: isRefining
                                ? null
                                : () => _refineWithAi(
                                    post,
                                    'Viết lại câu mở đầu tự nhiên, thu hút người đọc dừng lại nhưng vẫn chuẩn mực chuyên gia.',
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Infographic & Scientific Figure Studio
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Thẻ Nghiên Cứu ${vm.settings.handle}',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Tải ảnh thẻ về Thư viện',
                          visualDensity: VisualDensity.compact,
                          onPressed: _savingCardImage
                              ? null
                              : () => _downloadCardImage(post),
                          icon: _savingCardImage
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.download_rounded,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                        ),
                        TextButton.icon(
                          onPressed: () => _openEditDialog(post),
                          icon: const Icon(Icons.tune_rounded, size: 16),
                          label: const Text('Sửa số liệu'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    RepaintBoundary(
                      key: _reviewCardKey,
                      child: InfographicCard(post: post, settings: vm.settings),
                    ),
                    const SizedBox(height: 14),

                    // Row 1: 6 Curated Editorial Color Palettes!
                    const Text(
                      'Bảng màu tạp chí (1 chạm đổi tông màu thẻ & biểu đồ)',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: CardPalette.values.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final p = CardPalette.values[index];
                          final spec = CardPaletteSpec.of(p);
                          final selected = activePalette == p;
                          return InkWell(
                            onTap: () => vm.updatePost(
                              post.copyWith(cardPalette: p),
                            ),
                            borderRadius: BorderRadius.circular(100),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? spec.swatchColor
                                    : AppColors.surfaceSoft,
                                borderRadius: BorderRadius.circular(100),
                                border: Border.all(
                                  color: selected
                                      ? spec.swatchColor
                                      : AppColors.border,
                                  width: selected ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [spec.primary, spec.secondary],
                                      ),
                                      border: Border.all(
                                        color: selected
                                            ? Colors.white
                                            : Colors.black.withValues(
                                                alpha: 0.12,
                                              ),
                                        width: 1.4,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    p.label,
                                    style: TextStyle(
                                      fontSize: 11.8,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? Colors.white
                                          : AppColors.inkSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Row 2: Scientific Chart/Table Style Switcher
                    const Text(
                      'Kiểu hiển thị số liệu (tự động vẽ theo số liệu đã nhập)',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        for (final type in ScientificVisualType.values)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: type == ScientificVisualType.values.last
                                    ? 0
                                    : 6,
                              ),
                              child: InkWell(
                                onTap: () => vm.switchFigureType(post.id, type),
                                borderRadius: BorderRadius.circular(11),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                    horizontal: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: !showingAiPhoto &&
                                            activeFigType == type
                                        ? AppColors.sageTint
                                        : AppColors.surfaceSoft,
                                    borderRadius: BorderRadius.circular(11),
                                    border: Border.all(
                                      color: !showingAiPhoto &&
                                              activeFigType == type
                                          ? AppColors.primary
                                          : AppColors.border,
                                      width: !showingAiPhoto &&
                                              activeFigType == type
                                          ? 1.4
                                          : 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        _iconForVisualType(type),
                                        size: 16,
                                        color: !showingAiPhoto &&
                                                activeFigType == type
                                            ? AppColors.primary
                                            : AppColors.inkSecondary,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        type.shortLabel,
                                        maxLines: 1,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: !showingAiPhoto &&
                                                  activeFigType == type
                                              ? AppColors.primaryDark
                                              : AppColors.inkSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Row 3: AI Data Extraction + AI Diagram Image
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: FilledButton.tonalIcon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.sageTint,
                              foregroundColor: AppColors.primaryDark,
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: const BorderSide(
                                  color: AppColors.sageBorder,
                                ),
                              ),
                            ),
                            onPressed: isGeneratingFig
                                ? null
                                : () => _generateScientificFigure(post),
                            icon: isGeneratingFig
                                ? const SizedBox(
                                    width: 15,
                                    height: 15,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primary,
                                    ),
                                  )
                                : const Icon(
                                    Icons.analytics_outlined,
                                    size: 18,
                                  ),
                            label: Text(
                              isGeneratingFig
                                  ? 'Đang dựng số liệu...'
                                  : 'AI tạo Biểu đồ / Bảng',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: isGeneratingImg
                                ? null
                                : () => _generateAiImage(post),
                            icon: isGeneratingImg
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.auto_graph_rounded,
                                    size: 17,
                                  ),
                            label: Text(
                              isGeneratingImg ? 'Đang vẽ...' : 'Ảnh AI',
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Reply #1 & Citations Preview Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.amberTint,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'REPLY #1 TỰ CHUẨN BỊ',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.amber,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.successTint,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_user_outlined,
                                size: 13,
                                color: AppColors.success,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                post.isSafe ? 'Chuẩn Meta' : 'Cần đọc kỹ',
                                style: const TextStyle(
                                  fontSize: 10.8,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      post.reply1Text,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.inkSecondary,
                        height: 1.5,
                      ),
                    ),
                    if (post.citations.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final cite in post.citations)
                            InkWell(
                              onTap: cite.url.isEmpty
                                  ? null
                                  : () => launchUrl(
                                      Uri.parse(cite.url),
                                      mode: LaunchMode.externalApplication,
                                    ),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.sageTint,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.link_rounded,
                                      size: 13,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        cite.source.isNotEmpty
                                            ? cite.source
                                            : cite.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11.2,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),

        // Sticky Review Action Bar (above floating nav bar)
        Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Loại bỏ bài này',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.dangerTint,
                  foregroundColor: AppColors.danger,
                  padding: const EdgeInsets.all(12),
                ),
                onPressed: () async {
                  await vm.rejectPost(post.id);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã loại bỏ bài nháp.')),
                  );
                },
                icon: const Icon(Icons.delete_outline_rounded),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => _openEditDialog(post),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                ),
                child: const Text('Sửa'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    final slot = await vm.approveAndSchedulePost(post.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Đã duyệt & xếp lịch vào ${DateFormat("dd/MM 'lúc' HH:mm").format(slot)}!',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check_rounded, size: 19),
                  label: Text('Duyệt & Xếp ${vm.settings.formattedTime}'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _iconForVisualType(ScientificVisualType type) => switch (type) {
    ScientificVisualType.barChart => Icons.bar_chart_rounded,
    ScientificVisualType.horizontalBar => Icons.align_horizontal_left_rounded,
    ScientificVisualType.lineChart => Icons.show_chart_rounded,
    ScientificVisualType.table => Icons.table_chart_outlined,
  };
}


class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6.5),
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.primary),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.8,
                fontWeight: FontWeight.w600,
                color: AppColors.inkSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
