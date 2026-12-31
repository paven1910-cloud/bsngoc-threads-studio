import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/app_models.dart';
import '../../core/app_theme.dart';
import '../../core/infographic_card.dart';
import '../../core/post_editor_sheet.dart';
import '../../core/publish_assistant_sheet.dart';
import '../../view_models/studio_view_model.dart';

class ScheduleTab extends StatefulWidget {
  const ScheduleTab({
    super.key,
    required this.viewModel,
    required this.onGoToReview,
  });

  final StudioViewModel viewModel;
  final VoidCallback onGoToReview;

  @override
  State<ScheduleTab> createState() => _ScheduleTabState();
}

class _ScheduleTabState extends State<ScheduleTab> {
  late DateTime _focusedMonth;
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month, 1);
  }

  String _dayKey(DateTime dt) => '${dt.year}-${dt.month}-${dt.day}';

  String _formatVietnameseDate(DateTime dt) {
    const weekdays = [
      'Thứ Hai',
      'Thứ Ba',
      'Thứ Tư',
      'Thứ Năm',
      'Thứ Sáu',
      'Thứ Bảy',
      'Chủ Nhật',
    ];
    final wd = weekdays[dt.weekday - 1];
    return '$wd, ${DateFormat('dd/MM/yyyy').format(dt)}';
  }

  Future<void> _pickNewDateTime(ThreadPost post) async {
    final isPublished = post.status == PostStatus.published;
    final initial = isPublished
        ? (post.publishedAt ?? DateTime.now())
        : (post.scheduledAt ?? widget.viewModel.computeNextAvailableSlot());

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (pickedTime == null || !mounted) return;

    final nextDt = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    if (isPublished) {
      if (nextDt.isAfter(DateTime.now())) {
        final mode = await showModalBottomSheet<String>(
          context: context,
          backgroundColor: AppColors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (ctx) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Đổi sang ${DateFormat("dd/MM/yyyy 'lúc' HH:mm").format(nextDt)}',
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Bạn muốn chuyển bài này thành bài Hẹn lịch mới hay vẫn giữ trạng thái Đã đăng?',
                    style: TextStyle(fontSize: 13, color: AppColors.inkSecondary),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(ctx).pop('schedule'),
                    icon: const Icon(Icons.schedule_rounded, size: 18),
                    label: const Text('Chuyển thành Hẹn lịch (có chuông nhắc)'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(ctx).pop('published'),
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                    label: const Text('Chỉ đổi ngày lưu (vẫn là Đã đăng)'),
                  ),
                ],
              ),
            ),
          ),
        );
        if (mode == null || !mounted) return;
        if (mode == 'schedule') {
          await widget.viewModel.reschedulePost(post.id, nextDt);
        } else {
          await widget.viewModel.updatePublishedDate(post.id, nextDt);
        }
      } else {
        await widget.viewModel.updatePublishedDate(post.id, nextDt);
      }
    } else {
      await widget.viewModel.reschedulePost(post.id, nextDt);
    }

    if (!mounted) return;
    setState(() {
      _selectedDay = DateTime(nextDt.year, nextDt.month, nextDt.day);
      _focusedMonth = DateTime(nextDt.year, nextDt.month, 1);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Đã chuyển bài sang ${DateFormat("dd/MM 'lúc' HH:mm").format(nextDt)}.',
        ),
      ),
    );
  }

  Future<void> _editPost(ThreadPost post) async {
    await PostAndFigureEditorSheet.show(
      context,
      post: post,
      onSave: (updated) async {
        await widget.viewModel.updatePost(updated);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã cập nhật nội dung & biểu đồ bài đăng!'),
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteOrMove(ThreadPost post) async {
    final isPublished = post.status == PostStatus.published;
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isPublished
                    ? 'Xử lý bài đã đăng này?'
                    : 'Gỡ bài khỏi Lịch 22h?',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                post.cardTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                  color: AppColors.inkSecondary,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(ctx).pop('review'),
                icon: const Icon(Icons.undo_rounded, size: 18),
                label: const Text('Đưa lại về Bàn Duyệt Bài'),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.of(ctx).pop('delete'),
                icon: const Icon(Icons.delete_forever_rounded, size: 19),
                label: const Text('Xóa hẳn bài đăng này'),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Hủy'),
              ),
            ],
          ),
        ),
      ),
    );

    if (action == 'review') {
      await widget.viewModel.moveBackToReview(post.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã đưa bài trở lại Bàn Duyệt Bài.')),
      );
    } else if (action == 'delete') {
      await widget.viewModel.deletePostPermanently(post.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã xóa hẳn bài đăng.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final scheduled = vm.scheduledPosts;
    final activeCount = vm.activeScheduledPosts.length;
    final settings = vm.settings;

    final scheduledByDay = <String, List<ThreadPost>>{};
    for (final p in vm.activeScheduledPosts) {
      final dt = p.scheduledAt!;
      scheduledByDay.putIfAbsent(_dayKey(dt), () => []).add(p);
    }

    final publishedByDay = <String, List<ThreadPost>>{};
    for (final p in vm.publishedPosts) {
      final dt = p.publishedAt ?? p.scheduledAt ?? p.createdAt;
      publishedByDay.putIfAbsent(_dayKey(dt), () => []).add(p);
    }

    final selectedKey = _selectedDay != null ? _dayKey(_selectedDay!) : null;
    final selectedDayPosts = selectedKey == null
        ? const <ThreadPost>[]
        : [
            ...(publishedByDay[selectedKey] ?? const <ThreadPost>[]),
            ...(scheduledByDay[selectedKey] ?? const <ThreadPost>[]),
          ];

    final nextOpenSlot = vm.computeNextAvailableSlot();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 114),
      children: [
        // Header
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lịch Hẹn Đăng',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  'Nhịp ${settings.intervalDays} ngày/lần • Nhắc đăng lúc ${settings.formattedTime}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.amberTint,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: AppColors.amberBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.notifications_active_outlined,
                    size: 14,
                    color: AppColors.amber,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    settings.formattedTime,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.amber,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Interactive Monthly Calendar Card
        _MonthlyCalendarCard(
          focusedMonth: _focusedMonth,
          selectedDay: _selectedDay,
          scheduledDayKeys: scheduledByDay.keys.toSet(),
          publishedDayKeys: publishedByDay.keys.toSet(),
          onPreviousMonth: () => setState(() {
            _focusedMonth = DateTime(
              _focusedMonth.year,
              _focusedMonth.month - 1,
              1,
            );
          }),
          onNextMonth: () => setState(() {
            _focusedMonth = DateTime(
              _focusedMonth.year,
              _focusedMonth.month + 1,
              1,
            );
          }),
          onDayTap: (day) {
            setState(() {
              if (_selectedDay != null && _dayKey(_selectedDay!) == _dayKey(day)) {
                _selectedDay = null;
              } else {
                _selectedDay = day;
              }
            });
          },
        ),

        // INLINE SELECTED-DAY POSTS SECTION (directly below the calendar!)
        if (_selectedDay != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.35), width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${_formatVietnameseDate(_selectedDay!)} (${selectedDayPosts.length} bài)',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Đóng xem theo ngày',
                      onPressed: () => setState(() => _selectedDay = null),
                      icon: const Icon(Icons.close_rounded, size: 19),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (selectedDayPosts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Ngày này chưa có bài đã đăng hoặc hẹn lịch.',
                            style: TextStyle(
                              fontSize: 12.8,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: widget.onGoToReview,
                          child: const Text('Duyệt bài'),
                        ),
                      ],
                    ),
                  )
                else
                  for (var i = 0; i < selectedDayPosts.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == selectedDayPosts.length - 1 ? 0 : 10,
                      ),
                      child: _InlineDayPostCard(
                        post: selectedDayPosts[i],
                        settings: settings,
                        onReschedule: () => _pickNewDateTime(selectedDayPosts[i]),
                        onEdit: () => _editPost(selectedDayPosts[i]),
                        onDelete: () => _confirmDeleteOrMove(selectedDayPosts[i]),
                        onOpenPublish: () => PublishAssistantSheet.show(
                          context,
                          post: selectedDayPosts[i],
                          viewModel: vm,
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 14),

        // Coverage Status Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          decoration: BoxDecoration(
            color: AppColors.sageTint,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.sageBorder),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.event_available_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  activeCount == 0
                      ? 'Chưa có bài hẹn tới. Chạm vào bất kỳ ngày nào trên lịch để xem hoặc chỉnh bài.'
                      : 'Đủ bài cho ${vm.coverageDays} ngày tới ($activeCount bài đã duyệt) • Tự báo chuông lúc ${settings.formattedTime}',
                  style: const TextStyle(
                    fontSize: 12.8,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Upcoming Queue Header + Auto-rebalance button
        Row(
          children: [
            Text(
              'Hàng đợi lên sóng (${scheduled.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            if (activeCount >= 2)
              TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: () async {
                  await vm.rebalanceActiveSchedule();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Đã tự giãn lịch cách đều ${settings.intervalDays} ngày lúc ${settings.formattedTime}!',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.auto_fix_high_rounded, size: 15),
                label: const Text(
                  'Giãn đều lịch',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),

        for (var i = 0; i < scheduled.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ScheduledPostCard(
              post: scheduled[i],
              settings: settings,
              canMoveUp: i > 0,
              canMoveDown: i < scheduled.length - 1,
              onMoveUp: () => vm.swapScheduleOrder(
                scheduled[i].id,
                scheduled[i - 1].id,
              ),
              onMoveDown: () => vm.swapScheduleOrder(
                scheduled[i].id,
                scheduled[i + 1].id,
              ),
              onTogglePause: () => vm.togglePauseScheduledPost(scheduled[i].id),
              onReschedule: () => _pickNewDateTime(scheduled[i]),
              onEdit: () => _editPost(scheduled[i]),
              onDelete: () => _confirmDeleteOrMove(scheduled[i]),
              onPublishNow: () => PublishAssistantSheet.show(
                context,
                post: scheduled[i],
                viewModel: vm,
              ),
            ),
          ),

        // Next empty slot card
        InkWell(
          onTap: widget.onGoToReview,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.sageTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ô trống kế tiếp: ${DateFormat('dd/MM/yyyy • HH:mm').format(nextOpenSlot)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        vm.pendingReviewPosts.isNotEmpty
                            ? 'Còn ${vm.pendingReviewPosts.length} bài chờ duyệt — chạm để duyệt lấp lịch'
                            : 'Chạm để mở hàng chờ hoặc tạo thêm chủ đề mới',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InlineDayPostCard extends StatelessWidget {
  const _InlineDayPostCard({
    required this.post,
    required this.settings,
    required this.onReschedule,
    required this.onEdit,
    required this.onDelete,
    required this.onOpenPublish,
  });

  final ThreadPost post;
  final StudioSettings settings;
  final VoidCallback onReschedule;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onOpenPublish;

  @override
  Widget build(BuildContext context) {
    final isPublished = post.status == PostStatus.published;
    final dt = isPublished
        ? (post.publishedAt ?? post.createdAt)
        : (post.scheduledAt ?? post.createdAt);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isPublished
              ? AppColors.success.withValues(alpha: 0.42)
              : AppColors.sageBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status badge + Quick Reschedule / Edit / Delete icons
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isPublished ? AppColors.successTint : AppColors.sageTint,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPublished
                          ? Icons.check_circle_rounded
                          : Icons.schedule_rounded,
                      size: 13,
                      color: isPublished ? AppColors.success : AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isPublished
                          ? 'Đã đăng • ${DateFormat('HH:mm').format(dt)}'
                          : 'Hẹn lịch • ${DateFormat('HH:mm').format(dt)}',
                      style: TextStyle(
                        fontSize: 11.2,
                        fontWeight: FontWeight.w700,
                        color: isPublished
                            ? AppColors.success
                            : AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Đổi ngày giờ',
                onPressed: onReschedule,
                icon: const Icon(
                  Icons.edit_calendar_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Sửa bài & biểu đồ',
                onPressed: onEdit,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Xóa bài',
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 68,
                height: 90,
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
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      post.mainText,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.inkSecondary,
                        height: 1.44,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                  ),
                  onPressed: onReschedule,
                  icon: const Icon(Icons.event_repeat_rounded, size: 16),
                  label: const Text('Đổi ngày', style: TextStyle(fontSize: 12.5)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                  ),
                  onPressed: onOpenPublish,
                  icon: Icon(
                    isPublished
                        ? Icons.visibility_outlined
                        : Icons.send_rounded,
                    size: 16,
                  ),
                  label: Text(
                    isPublished ? 'Xem ảnh / Copy lại' : 'Đăng lên Threads',
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthlyCalendarCard extends StatelessWidget {
  const _MonthlyCalendarCard({
    required this.focusedMonth,
    required this.selectedDay,
    required this.scheduledDayKeys,
    required this.publishedDayKeys,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onDayTap,
  });

  final DateTime focusedMonth;
  final DateTime? selectedDay;
  final Set<String> scheduledDayKeys;
  final Set<String> publishedDayKeys;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onDayTap;

  static const _weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(
      focusedMonth.year,
      focusedMonth.month,
    );
    final leadingBlanks = focusedMonth.weekday - 1;
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Tháng ${focusedMonth.month} / ${focusedMonth.year}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onPreviousMonth,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onNextMonth,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final w in _weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      w,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 0.94,
            ),
            itemBuilder: (context, index) {
              final day = index - leadingBlanks + 1;
              if (day < 1 || day > daysInMonth) {
                return const SizedBox.shrink();
              }
              final date = DateTime(focusedMonth.year, focusedMonth.month, day);
              final key = '${date.year}-${date.month}-${date.day}';
              final isScheduled = scheduledDayKeys.contains(key);
              final isPublished = publishedDayKeys.contains(key);
              final isToday = now.year == date.year &&
                  now.month == date.month &&
                  now.day == date.day;
              final isSelected = selectedDay != null &&
                  selectedDay!.year == date.year &&
                  selectedDay!.month == date.month &&
                  selectedDay!.day == date.day;

              return InkWell(
                onTap: () => onDayTap(date),
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 31,
                      height: 31,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isScheduled
                            ? AppColors.primary
                            : isPublished
                            ? AppColors.successTint
                            : isToday
                            ? AppColors.amberTint
                            : Colors.transparent,
                        border: isSelected
                            ? Border.all(color: AppColors.primaryDark, width: 2.0)
                            : isToday && !isScheduled
                            ? Border.all(color: AppColors.amber, width: 1.4)
                            : isPublished && !isScheduled
                            ? Border.all(
                                color: AppColors.success.withValues(alpha: 0.45),
                                width: 1.1,
                              )
                            : null,
                      ),
                      child: Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: isScheduled || isPublished || isToday || isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isScheduled
                              ? Colors.white
                              : isPublished
                              ? AppColors.success
                              : isToday
                              ? AppColors.amber
                              : AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    SizedBox(
                      height: 6,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isPublished)
                            Container(
                              width: 5.5,
                              height: 5.5,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.success,
                              ),
                            ),
                          if (isPublished && isScheduled)
                            const SizedBox(width: 3),
                          if (isScheduled && !isPublished)
                            Container(
                              width: 4.5,
                              height: 4.5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primary.withValues(alpha: 0.45),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _CalendarLegendDot(
                  color: AppColors.success,
                  label: 'Đã đăng Threads',
                ),
                SizedBox(width: 14),
                _CalendarLegendDot(
                  color: AppColors.primary,
                  label: 'Hẹn lịch 22:00',
                ),
                SizedBox(width: 14),
                _CalendarLegendDot(
                  color: AppColors.amber,
                  label: 'Hôm nay',
                  outlined: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Chạm vào ngày trên lịch để xem, đổi ngày hoặc xóa bài ngay bên dưới',
            style: TextStyle(fontSize: 11, color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _CalendarLegendDot extends StatelessWidget {
  const _CalendarLegendDot({
    required this.color,
    required this.label,
    this.outlined = false,
  });

  final Color color;
  final String label;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8.5,
          height: 8.5,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: outlined ? Colors.transparent : color,
            border: outlined ? Border.all(color: color, width: 1.6) : null,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.inkSecondary,
          ),
        ),
      ],
    );
  }
}

class _ScheduledPostCard extends StatelessWidget {
  const _ScheduledPostCard({
    required this.post,
    required this.settings,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onTogglePause,
    required this.onReschedule,
    required this.onEdit,
    required this.onDelete,
    required this.onPublishNow,
  });

  final ThreadPost post;
  final StudioSettings settings;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onTogglePause;
  final VoidCallback onReschedule;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onPublishNow;

  String _formatVietnameseDate(DateTime dt) {
    const weekdays = [
      'Thứ Hai',
      'Thứ Ba',
      'Thứ Tư',
      'Thứ Năm',
      'Thứ Sáu',
      'Thứ Bảy',
      'Chủ Nhật',
    ];
    final wd = weekdays[dt.weekday - 1];
    return '$wd, ${DateFormat('dd/MM • HH:mm').format(dt)}';
  }

  @override
  Widget build(BuildContext context) {
    final isPaused = post.status == PostStatus.paused;
    final dt = post.scheduledAt;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isPaused ? AppColors.border : AppColors.sageBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: onReschedule,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isPaused ? AppColors.surfaceSoft : AppColors.sageTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: isPaused ? AppColors.inkMuted : AppColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        dt != null ? _formatVietnameseDate(dt) : 'Chưa đặt giờ',
                        style: TextStyle(
                          fontSize: 11.8,
                          fontWeight: FontWeight.w700,
                          color: isPaused
                              ? AppColors.inkMuted
                              : AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Sửa nội dung & biểu đồ',
                onPressed: onEdit,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 19,
                  color: AppColors.primary,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Xóa khỏi lịch',
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: AppColors.danger,
                ),
              ),
              Transform.scale(
                scale: 0.85,
                child: Switch.adaptive(
                  value: !isPaused,
                  activeTrackColor: AppColors.primary,
                  onChanged: (_) => onTogglePause(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          InkWell(
            onTap: onEdit,
            borderRadius: BorderRadius.circular(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 68,
                  height: 90,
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isPaused ? AppColors.inkMuted : AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        post.mainText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Chạm để sửa bài hoặc đổi biểu đồ',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Đẩy lên trước',
                onPressed: canMoveUp ? onMoveUp : null,
                icon: const Icon(Icons.arrow_upward_rounded, size: 18),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Đẩy xuống sau',
                onPressed: canMoveDown ? onMoveDown : null,
                icon: const Icon(Icons.arrow_downward_rounded, size: 18),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Đổi ngày giờ',
                onPressed: onReschedule,
                icon: const Icon(Icons.edit_calendar_outlined, size: 18),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: onPublishNow,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
                icon: const Icon(Icons.send_rounded, size: 16),
                label: const Text('Đăng lên Threads'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
