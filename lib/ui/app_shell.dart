import 'package:material_ui/material_ui.dart';

import '../data/services/app_update_service.dart';
import '../data/services/notification_service.dart';
import 'core/app_theme.dart';
import 'core/publish_assistant_sheet.dart';
import 'features/history/history_settings_tab.dart';
import 'features/review/review_tab.dart';
import 'features/schedule/schedule_tab.dart';
import 'features/topics/topics_tab.dart';
import 'view_models/studio_view_model.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.viewModel});

  final StudioViewModel viewModel;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  int _historySubTab = 0;
  AppUpdateInfo? _availableUpdate;
  double? _bannerDownloadProgress;

  @override
  void initState() {
    super.initState();
    NotificationService.instance.onNotificationTap = (postId) {
      final post = widget.viewModel.findPostById(postId);
      if (post != null && mounted) {
        setState(() => _selectedIndex = 2);
        PublishAssistantSheet.show(
          context,
          post: post,
          viewModel: widget.viewModel,
        );
      }
    };
    _checkUpdateSilently();
  }

  Future<void> _checkUpdateSilently() async {
    try {
      final feedUrl = widget.viewModel.settings.effectiveUpdateFeedUrl;
      final info = await AppUpdateService.checkForUpdate(feedUrl);
      if (mounted && info.isNewer && info.apkUrl.isNotEmpty) {
        setState(() => _availableUpdate = info);
      }
    } catch (_) {
      // Ignore offline or unreachable update feed silently
    }
  }

  Future<void> _installBannerUpdate() async {
    final info = _availableUpdate;
    if (info == null) return;
    setState(() => _bannerDownloadProgress = 0.02);
    try {
      final status = await AppUpdateService.downloadAndInstallApk(
        info.apkUrl,
        onProgress: (p) {
          if (mounted) setState(() => _bannerDownloadProgress = p);
        },
      );
      if (!mounted) return;
      if (status == 'PERMISSION_NEEDED') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Bật "Cho phép cài đặt từ nguồn này", sau đó chạm lại Cập nhật nhé!',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _bannerDownloadProgress = null);
    }
  }

  void _openTab(int index, {int? historySubTab}) {
    setState(() {
      _selectedIndex = index;
      if (historySubTab != null) {
        _historySubTab = historySubTab;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        if (widget.viewModel.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        final pendingCount = widget.viewModel.pendingReviewPosts.length;

        final pages = [
          TopicsTab(
            viewModel: widget.viewModel,
            onGoToReview: () => _openTab(1),
            onGoToSettings: () => _openTab(3, historySubTab: 1),
          ),
          ReviewTab(
            viewModel: widget.viewModel,
            onGoToTopics: () => _openTab(0),
          ),
          ScheduleTab(
            viewModel: widget.viewModel,
            onGoToReview: () => _openTab(1),
          ),
          HistorySettingsTab(
            viewModel: widget.viewModel,
            initialSubTab: _historySubTab,
          ),
        ];

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    if (_availableUpdate != null)
                      Container(
                        margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.amberTint,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.amberBorder),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.system_update_rounded,
                                  size: 18,
                                  color: AppColors.amber,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _bannerDownloadProgress != null
                                        ? 'Đang tải v${_availableUpdate!.versionName} (${(_bannerDownloadProgress! * 100).round()}%)...'
                                        : 'Có bản mới v${_availableUpdate!.versionName}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                                if (_bannerDownloadProgress == null) ...[
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.amber,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      minimumSize: Size.zero,
                                    ),
                                    onPressed: _installBannerUpdate,
                                    child: const Text(
                                      'Cập nhật',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  InkWell(
                                    onTap: () =>
                                        setState(() => _availableUpdate = null),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 16,
                                        color: AppColors.inkMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (_bannerDownloadProgress != null) ...[
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: _bannerDownloadProgress,
                                  minHeight: 5,
                                  color: AppColors.amber,
                                  backgroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    Expanded(
                      child: IndexedStack(index: _selectedIndex, children: pages),
                    ),
                  ],
                ),

                // Floating Luxury Bottom Navigation Pill
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark.withValues(alpha: 0.96),
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryDark.withValues(alpha: 0.28),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          _NavPillItem(
                            icon: Icons.auto_awesome_outlined,
                            activeIcon: Icons.auto_awesome_rounded,
                            label: 'Chủ đề',
                            selected: _selectedIndex == 0,
                            onTap: () => _openTab(0),
                          ),
                          _NavPillItem(
                            icon: Icons.fact_check_outlined,
                            activeIcon: Icons.fact_check_rounded,
                            label: 'Duyệt bài',
                            badgeCount: pendingCount,
                            selected: _selectedIndex == 1,
                            onTap: () => _openTab(1),
                          ),
                          _NavPillItem(
                            icon: Icons.calendar_month_outlined,
                            activeIcon: Icons.calendar_month_rounded,
                            label: 'Lịch 22h',
                            selected: _selectedIndex == 2,
                            onTap: () => _openTab(2),
                          ),
                          _NavPillItem(
                            icon: Icons.tune_outlined,
                            activeIcon: Icons.tune_rounded,
                            label: 'Kênh',
                            selected: _selectedIndex == 3,
                            onTap: () => _openTab(3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NavPillItem extends StatelessWidget {
  const _NavPillItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          decoration: BoxDecoration(
            color: selected
                ? Colors.white.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    selected ? activeIcon : icon,
                    size: 21,
                    color: selected
                        ? const Color(0xFFF3C583)
                        : Colors.white.withValues(alpha: 0.68),
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      right: -10,
                      top: -5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.amber,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          badgeCount > 99 ? '99+' : '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.68),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
