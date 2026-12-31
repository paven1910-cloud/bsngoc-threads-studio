import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/services/app_update_service.dart';
import '../../../data/services/notification_service.dart';
import '../../../domain/models/app_models.dart';
import '../../core/app_theme.dart';
import '../../core/infographic_card.dart';
import '../../core/publish_assistant_sheet.dart';
import '../../view_models/studio_view_model.dart';

class HistorySettingsTab extends StatefulWidget {
  const HistorySettingsTab({
    super.key,
    required this.viewModel,
    this.initialSubTab = 0,
  });

  final StudioViewModel viewModel;
  final int initialSubTab;

  @override
  State<HistorySettingsTab> createState() => _HistorySettingsTabState();
}

class _HistorySettingsTabState extends State<HistorySettingsTab> {
  late int _subTab;
  late TextEditingController _apiKeyCtrl;
  late TextEditingController _handleCtrl;
  late TextEditingController _footerCtrl;
  late TextEditingController _disclaimerCtrl;
  late TextEditingController _updateFeedCtrl;
  bool _obscureKey = true;
  bool _checkingUpdate = false;
  double? _downloadProgress;
  String _updateStatus = '';

  @override
  void initState() {
    super.initState();
    _subTab = widget.initialSubTab;
    final s = widget.viewModel.settings;
    _apiKeyCtrl = TextEditingController(text: s.geminiApiKey);
    _handleCtrl = TextEditingController(text: s.handle);
    _footerCtrl = TextEditingController(text: s.authorFooter);
    _disclaimerCtrl = TextEditingController(text: s.defaultDisclaimer);
    _updateFeedCtrl = TextEditingController(text: s.effectiveUpdateFeedUrl);
  }

  @override
  void didUpdateWidget(covariant HistorySettingsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSubTab != oldWidget.initialSubTab) {
      _subTab = widget.initialSubTab;
    }
  }

  @override
  void dispose() {
    _apiKeyCtrl.dispose();
    _handleCtrl.dispose();
    _footerCtrl.dispose();
    _disclaimerCtrl.dispose();
    _updateFeedCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    final current = widget.viewModel.settings;
    final handle = _handleCtrl.text.trim();
    await widget.viewModel.updateSettings(
      current.copyWith(
        geminiApiKey: _apiKeyCtrl.text.trim(),
        handle: handle.isEmpty
            ? '@bsngocyhgt'
            : (handle.startsWith('@') ? handle : '@$handle'),
        authorFooter: _footerCtrl.text.trim().isEmpty
            ? 'BS. Ngọc • Y học giới tính'
            : _footerCtrl.text.trim(),
        defaultDisclaimer: _disclaimerCtrl.text.trim().isEmpty
            ? current.defaultDisclaimer
            : _disclaimerCtrl.text.trim(),
        updateFeedUrl: _updateFeedCtrl.text.trim(),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã lưu cài đặt kênh & cấu hình AI!')),
    );
  }

  Future<void> _checkAndInstallUpdate() async {
    final feedUrl = _updateFeedCtrl.text.trim();
    await widget.viewModel.updateSettings(
      widget.viewModel.settings.copyWith(updateFeedUrl: feedUrl),
    );

    setState(() {
      _checkingUpdate = true;
      _downloadProgress = null;
      _updateStatus = 'Đang kiểm tra bản cập nhật mới...';
    });

    try {
      final info = await AppUpdateService.checkForUpdate(feedUrl);
      if (!mounted) return;

      if (!info.isNewer || info.apkUrl.isEmpty) {
        setState(() {
          _updateStatus =
              'Bạn đang dùng bản mới nhất (v${AppUpdateService.currentVersionName}).';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ứng dụng đang ở phiên bản mới nhất!')),
        );
        return;
      }

      setState(() {
        _downloadProgress = 0.02;
        _updateStatus = 'Tìm thấy v${info.versionName} • Đang tải về...';
      });

      final installStatus = await AppUpdateService.downloadAndInstallApk(
        info.apkUrl,
        onProgress: (p) {
          if (!mounted) return;
          setState(() {
            _downloadProgress = p;
            _updateStatus =
                'Đang tải v${info.versionName} (${(p * 100).round()}%)...';
          });
        },
      );

      if (!mounted) return;
      if (installStatus == 'PERMISSION_NEEDED') {
        setState(() {
          _updateStatus =
              'Hãy bật "Cho phép cài đặt từ nguồn này" trong cửa sổ vừa mở, rồi bấm Cập nhật lại 1 lần nữa.';
        });
      } else {
        setState(() {
          _updateStatus =
              'Đã mở trình cài đặt v${info.versionName}. Bấm "Cập nhật" để nâng cấp ngay!';
        });
      }
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() => _updateStatus = msg);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), duration: const Duration(seconds: 4)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _checkingUpdate = false;
          _downloadProgress = null;
        });
      }
    }
  }

  Future<void> _pickDefaultTime() async {
    final s = widget.viewModel.settings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: s.scheduleHour, minute: s.scheduleMinute),
    );
    if (picked == null) return;
    await widget.viewModel.updateSettings(
      s.copyWith(scheduleHour: picked.hour, scheduleMinute: picked.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final published = vm.publishedPosts;
    final settings = vm.settings;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 114),
      children: [
        // Top Segmented Switcher
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _SegmentButton(
                label: 'Đã đăng (${published.length})',
                selected: _subTab == 0,
                onTap: () => setState(() => _subTab = 0),
              ),
              _SegmentButton(
                label: 'Cài đặt & Gemini AI',
                selected: _subTab == 1,
                onTap: () => setState(() => _subTab = 1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        if (_subTab == 0)
          ..._buildPublishedSection(context, published, settings)
        else
          ..._buildSettingsSection(context, settings),
      ],
    );
  }

  List<Widget> _buildPublishedSection(
    BuildContext context,
    List<ThreadPost> published,
    StudioSettings settings,
  ) {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.sageTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.alternate_email_rounded,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kênh ${settings.handle}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${published.length} bài đã xuất bản trên Threads',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed: () {
                final cleanHandle = settings.handle.replaceFirst('@', '');
                launchUrl(
                  Uri.parse('https://www.threads.net/@$cleanHandle'),
                  mode: LaunchMode.externalApplication,
                );
              },
              icon: const Icon(Icons.open_in_new_rounded, size: 15),
              label: const Text('Mở kênh'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      if (published.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 42),
          child: Center(
            child: Text(
              'Chưa có bài nào được đánh dấu Đã đăng.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        )
      else
        for (final post in published)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(15),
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
                          color: AppColors.successTint,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          post.publishedAt != null
                              ? 'Đã đăng • ${DateFormat('dd/MM/yyyy HH:mm').format(post.publishedAt!)}'
                              : 'Đã đăng',
                          style: const TextStyle(
                            fontSize: 11.2,
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => PublishAssistantSheet.show(
                          context,
                          post: post,
                          viewModel: widget.viewModel,
                        ),
                        child: const Text('Xem / Copy lại'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 64,
                        height: 85,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: IgnorePointer(
                            child: FittedBox(
                              fit: BoxFit.contain,
                              child: SizedBox(
                                width: 340,
                                child: InfographicCard(
                                  post: post,
                                  settings: settings,
                                  borderRadius: 22,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.cardTitle,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              post.mainText,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppColors.inkSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    ];
  }

  List<Widget> _buildSettingsSection(
    BuildContext context,
    StudioSettings settings,
  ) {
    return [
      // Gemini API Key Card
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
                const Icon(
                  Icons.key_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Kết nối Gemini AI (Miễn phí)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Dán khóa API từ Google AI Studio để AI tự tra cứu y văn, viết 10 bài và vẽ minh họa ngay trên điện thoại của bạn.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.inkSecondary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _apiKeyCtrl,
              obscureText: _obscureKey,
              decoration: InputDecoration(
                hintText: 'Dán Gemini API Key (AIza...)',
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscureKey = !_obscureKey),
                  icon: Icon(
                    _obscureKey
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse('https://aistudio.google.com/apikey'),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 15),
                  label: const Text('Lấy Key miễn phí'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: _saveSettings,
                    child: const Text('Lưu cấu hình'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              activeTrackColor: AppColors.primary,
              title: const Text(
                'Tự động vẽ minh họa AI khi tạo lô',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Tắt để dùng minh họa vector y khoa tích hợp (nhanh & miễn phí). Bạn vẫn bấm vẽ AI cho từng bài được.',
                style: TextStyle(fontSize: 12, color: AppColors.inkMuted),
              ),
              value: settings.enableAiIllustration,
              onChanged: (v) => widget.viewModel.updateSettings(
                settings.copyWith(enableAiIllustration: v),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),

      // Brand Identity Card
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
            Text(
              'Nhận diện Kênh & Thẻ Infographic',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tên tài khoản Threads trên chân ảnh',
              style: TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w600,
                color: AppColors.inkSecondary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(controller: _handleCtrl),
            const SizedBox(height: 12),
            const Text(
              'Dòng chức danh góc phải chân ảnh',
              style: TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w600,
                color: AppColors.inkSecondary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(controller: _footerCtrl),
            const SizedBox(height: 12),
            const Text(
              'Khuyến cáo y khoa cố định cuối Reply #1',
              style: TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w600,
                color: AppColors.inkSecondary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(controller: _disclaimerCtrl, maxLines: 3),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saveSettings,
                child: const Text('Cập nhật nhận diện kênh'),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),

      // Schedule & Reminders Card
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
            Text(
              'Lịch Nhắc Đăng Tự Động',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Khoảng cách giữa các bài',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                for (final days in [2, 3, 4])
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text('$days ngày'),
                      selected: settings.intervalDays == days,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: settings.intervalDays == days
                            ? Colors.white
                            : AppColors.inkSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                      showCheckmark: false,
                      onSelected: (_) => widget.viewModel.updateSettings(
                        settings.copyWith(intervalDays: days),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Giờ nhắc đăng mặc định',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _pickDefaultTime,
                  icon: const Icon(Icons.access_time_rounded, size: 17),
                  label: Text(settings.formattedTime),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await NotificationService.instance.sendTestReminder(settings);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Đã gửi thông báo nhắc lịch thử lên thanh trạng thái!',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.notifications_active_outlined, size: 18),
                label: const Text('Gửi thông báo nhắc lịch thử ngay'),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),

      // 1-Tap In-App Auto-Updater Card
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
                const Icon(
                  Icons.system_update_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Cập nhật Ứng dụng trong App',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.sageTint,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: const Text(
                    'v${AppUpdateService.currentVersionName}',
                    style: TextStyle(
                      fontSize: 11.2,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Khi gắn đường dẫn cập nhật (latest.json từ GitHub Releases hoặc Cloud), bạn chỉ cần bấm 1 nút bên dưới là app tự tải và cài đè phiên bản mới mà không cần tự tải file từ chat.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.inkSecondary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _updateFeedCtrl,
              decoration: const InputDecoration(
                hintText: 'https://.../latest.json (hoặc link .apk)',
              ),
            ),
            if (_downloadProgress != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: _downloadProgress,
                  minHeight: 7,
                  color: AppColors.primary,
                  backgroundColor: AppColors.sageTint,
                ),
              ),
            ],
            if (_updateStatus.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _updateStatus,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _checkingUpdate ? null : _checkAndInstallUpdate,
                icon: _checkingUpdate
                    ? const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.cloud_download_outlined, size: 19),
                label: Text(
                  _checkingUpdate
                      ? 'Đang xử lý cập nhật...'
                      : 'Kiểm tra & Cập nhật ngay',
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
