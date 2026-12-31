import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/services/gallery_saver_service.dart';
import '../../domain/models/app_models.dart';
import '../view_models/studio_view_model.dart';
import 'app_theme.dart';
import 'infographic_card.dart';

class PublishAssistantSheet extends StatefulWidget {
  const PublishAssistantSheet({
    super.key,
    required this.post,
    required this.viewModel,
  });

  final ThreadPost post;
  final StudioViewModel viewModel;

  static Future<void> show(
    BuildContext context, {
    required ThreadPost post,
    required StudioViewModel viewModel,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PublishAssistantSheet(post: post, viewModel: viewModel),
    );
  }

  @override
  State<PublishAssistantSheet> createState() => _PublishAssistantSheetState();
}

class _PublishAssistantSheetState extends State<PublishAssistantSheet> {
  final GlobalKey _cardBoundaryKey = GlobalKey();
  bool _imageSaved = false;
  bool _step1Done = false;
  bool _step2Done = false;
  bool _savingGallery = false;
  bool _exportingShare = false;

  Future<void> _saveImageToGallery({bool alsoCopyMainText = false}) async {
    setState(() => _savingGallery = true);
    try {
      if (alsoCopyMainText) {
        await Clipboard.setData(ClipboardData(text: widget.post.mainText));
      }
      final pngBytes = await InfographicCard.capturePng(
        _cardBoundaryKey,
        pixelRatio: 3.5,
      );
      await GallerySaverService.savePngToGallery(
        pngBytes,
        postId: widget.post.id,
      );
      await HapticFeedback.mediumImpact();

      if (!mounted) return;
      setState(() {
        _imageSaved = true;
        if (alsoCopyMainText) _step1Done = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            alsoCopyMainText
                ? 'Đã lưu ảnh vào Thư viện (Pictures/BSNgoc_Threads) & copy bài chính!'
                : 'Đã lưu ảnh thẻ vào Thư viện ảnh (album BSNgoc_Threads)!',
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể lưu ảnh về máy: $e')),
      );
    } finally {
      if (mounted) setState(() => _savingGallery = false);
    }
  }

  Future<void> _copyMainTextAndShareImage() async {
    setState(() => _exportingShare = true);
    try {
      await Clipboard.setData(ClipboardData(text: widget.post.mainText));
      await HapticFeedback.mediumImpact();

      final pngBytes = await InfographicCard.capturePng(
        _cardBoundaryKey,
        pixelRatio: 3.5,
      );
      final filePath = await widget.viewModel.exportShareImage(
        pngBytes,
        widget.post.id,
      );

      if (!mounted) return;
      setState(() => _step1Done = true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã copy bài chính! Chọn app Threads trong bảng chia sẻ rồi dán nội dung.',
          ),
          duration: Duration(seconds: 3),
        ),
      );

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(filePath, mimeType: 'image/png')],
          text: widget.post.mainText,
          subject: widget.post.cardTitle,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể xuất ảnh chia sẻ: $e')),
      );
    } finally {
      if (mounted) setState(() => _exportingShare = false);
    }
  }

  static Uri buildThreadsIntentUri(String mainText) {
    final encoded = Uri.encodeComponent(mainText);
    return Uri.parse('https://www.threads.net/intent/post?text=$encoded');
  }

  Future<void> _openThreadsComposer({bool withMainText = true}) async {
    if (withMainText) {
      await Clipboard.setData(ClipboardData(text: widget.post.mainText));
      setState(() => _step1Done = true);
    }
    await HapticFeedback.lightImpact();

    final uri = withMainText
        ? buildThreadsIntentUri(widget.post.mainText)
        : Uri.parse('https://www.threads.net/');

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã copy nội dung vào bộ nhớ tạm. Hãy mở app Threads trên máy và dán.',
          ),
        ),
      );
    }
  }

  Future<void> _copyReply1() async {
    await Clipboard.setData(ClipboardData(text: widget.post.reply1Text));
    await HapticFeedback.mediumImpact();
    setState(() => _step2Done = true);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Đã copy Reply #1 (Nguồn y khoa + Khuyến cáo)! Mở Threads để dán bình luận đầu tiên.',
        ),
      ),
    );
  }

  Future<void> _confirmPublished() async {
    await widget.viewModel.markAsPublished(widget.post.id);
    await HapticFeedback.heavyImpact();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Tuyệt vời! Đã đánh dấu bài đã lên sóng trên ${widget.viewModel.settings.handle}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.viewModel.settings;
    final post = widget.post;

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.65,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.canvas,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 4.5,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 14, 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        gradient: AppColors.heroGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Trợ lý Đăng Threads 15 giây',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'Kênh ${settings.handle} • Không cần Meta API',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.inkMuted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.border),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                  children: [
                    // High-res RepaintBoundary for PNG Gallery Save & Share
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 270),
                        child: RepaintBoundary(
                          key: _cardBoundaryKey,
                          child: InfographicCard(
                            post: post,
                            settings: settings,
                            borderRadius: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Direct prominent Save Image to Gallery CTA right under the card!
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 270),
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: _imageSaved
                                ? AppColors.success
                                : AppColors.primary,
                            minimumSize: const Size.fromHeight(46),
                          ),
                          onPressed: _savingGallery
                              ? null
                              : () => _saveImageToGallery(),
                          icon: _savingGallery
                              ? const SizedBox(
                                  width: 17,
                                  height: 17,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  _imageSaved
                                      ? Icons.check_circle_rounded
                                      : Icons.download_rounded,
                                  size: 20,
                                ),
                          label: Text(
                            _savingGallery
                                ? 'Đang lưu ảnh nét cao...'
                                : (_imageSaved
                                    ? 'Đã lưu vào Thư viện ảnh ✓'
                                    : 'Tải ảnh về Thư viện máy'),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // STEP 1 CARD
                    _StepCard(
                      stepNumber: '1',
                      done: _step1Done,
                      title: 'Đăng Bài chính + Thẻ Infographic',
                      subtitle:
                          'Tải ảnh về Thư viện (hiện ngay đầu bộ sưu tập) rồi mở Threads dán chữ',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSoft,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              post.mainText,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppColors.ink, height: 1.5),
                            ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _savingGallery
                                ? null
                                : () async {
                                    await _saveImageToGallery(
                                      alsoCopyMainText: true,
                                    );
                                    if (!mounted) return;
                                    await _openThreadsComposer(
                                      withMainText: true,
                                    );
                                  },
                            icon: const Icon(
                              Icons.download_for_offline_rounded,
                              size: 19,
                            ),
                            label: const Text(
                              'Tải ảnh + Copy chữ & Mở Threads',
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    await Clipboard.setData(
                                      ClipboardData(text: post.mainText),
                                    );
                                    setState(() => _step1Done = true);
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Đã copy nội dung bài chính!',
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.copy_rounded, size: 16),
                                  label: const Text('Copy chữ'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _exportingShare
                                      ? null
                                      : _copyMainTextAndShareImage,
                                  icon: const Icon(
                                    Icons.ios_share_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    _exportingShare ? 'Đang gửi...' : 'Chia sẻ',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // STEP 2 CARD
                    _StepCard(
                      stepNumber: '2',
                      done: _step2Done,
                      title: 'Dán Reply #1 (Nguồn y khoa & Khuyến cáo)',
                      subtitle:
                          'Ngay sau khi đăng bài chính, trả lời dưới bài bằng đoạn trích dẫn chuẩn này',
                      accentColor: AppColors.amber,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.amberTint.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.amberBorder),
                            ),
                            child: Text(
                              post.reply1Text,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppColors.ink, height: 1.48),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.amber,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: _copyReply1,
                                  icon: const Icon(
                                    Icons.bookmark_added_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Copy Reply #1'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _openThreadsComposer(withMainText: false),
                                  icon: const Icon(
                                    Icons.open_in_new_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Threads'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // STEP 3 CARD
                    if (post.status != PostStatus.published)
                      _StepCard(
                        stepNumber: '3',
                        done: false,
                        title: 'Xác nhận hoàn tất đăng bài',
                        subtitle:
                            'Lưu vào nhật ký Đã đăng và đếm lùi ${settings.intervalDays} ngày tới bài tiếp theo',
                        accentColor: AppColors.success,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.success,
                            minimumSize: const Size.fromHeight(50),
                          ),
                          onPressed: _confirmPublished,
                          icon: const Icon(Icons.check_circle_rounded),
                          label: const Text('Tôi đã đăng xong lên Threads'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.stepNumber,
    required this.done,
    required this.title,
    required this.subtitle,
    required this.child,
    this.accentColor = AppColors.primary,
  });

  final String stepNumber;
  final bool done;
  final String title;
  final String subtitle;
  final Widget child;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: done
              ? AppColors.success.withValues(alpha: 0.45)
              : AppColors.border,
          width: done ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? AppColors.success : accentColor,
                ),
                child: done
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 17,
                      )
                    : Text(
                        stepNumber,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.inkMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
