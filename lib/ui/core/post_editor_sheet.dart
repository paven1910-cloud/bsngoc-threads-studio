import 'package:material_ui/material_ui.dart';

import '../../domain/models/app_models.dart';
import 'app_theme.dart';
import 'card_palette_spec.dart';
import 'scientific_figure_view.dart';

/// Shared interactive visual editor for both ReviewTab and ScheduleTab,
/// featuring a real-time live chart/table preview as numbers are edited.
class PostAndFigureEditorSheet extends StatefulWidget {
  const PostAndFigureEditorSheet({
    super.key,
    required this.post,
    required this.onSave,
  });

  final ThreadPost post;
  final Future<void> Function(ThreadPost updated) onSave;

  static Future<void> show(
    BuildContext context, {
    required ThreadPost post,
    required Future<void> Function(ThreadPost updated) onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.canvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => PostAndFigureEditorSheet(post: post, onSave: onSave),
    );
  }

  @override
  State<PostAndFigureEditorSheet> createState() =>
      _PostAndFigureEditorSheetState();
}

class _EditablePointRow {
  _EditablePointRow({
    required String label,
    required String valueText,
    required this.highlight,
  }) : labelCtrl = TextEditingController(text: label),
       valueCtrl = TextEditingController(text: valueText);

  final TextEditingController labelCtrl;
  final TextEditingController valueCtrl;
  bool highlight;

  ChartDataPoint toPoint() {
    final text = valueCtrl.text.trim();
    final numeric = extractNumberFromText(text) ?? 0;
    return ChartDataPoint(
      label: labelCtrl.text.trim().isEmpty ? 'Mục' : labelCtrl.text.trim(),
      value: numeric,
      displayValue: text,
      highlight: highlight,
    );
  }

  void dispose() {
    labelCtrl.dispose();
    valueCtrl.dispose();
  }
}

class _PostAndFigureEditorSheetState extends State<PostAndFigureEditorSheet> {
  int _sectionTab = 0;

  late TextEditingController _mainCtrl;
  late TextEditingController _replyCtrl;
  late TextEditingController _badgeCtrl;
  late TextEditingController _titleCtrl;
  late TextEditingController _b1Ctrl;
  late TextEditingController _b2Ctrl;
  late TextEditingController _b3Ctrl;

  late ScientificVisualType _figType;
  late CardPalette _palette;
  late TextEditingController _figCaptionCtrl;
  late TextEditingController _figUnitCtrl;
  late TextEditingController _figSourceCtrl;
  late TextEditingController _tableCtrl;
  late List<_EditablePointRow> _pointRows;

  @override
  void initState() {
    super.initState();
    final p = widget.post;
    final fig = p.effectiveFigure;

    _mainCtrl = TextEditingController(text: p.mainText);
    _replyCtrl = TextEditingController(text: p.reply1Text);
    _badgeCtrl = TextEditingController(text: p.cardBadge);
    _titleCtrl = TextEditingController(text: p.cardTitle);
    _b1Ctrl = TextEditingController(
      text: p.cardBullets.isNotEmpty ? p.cardBullets[0] : '',
    );
    _b2Ctrl = TextEditingController(
      text: p.cardBullets.length > 1 ? p.cardBullets[1] : '',
    );
    _b3Ctrl = TextEditingController(
      text: p.cardBullets.length > 2 ? p.cardBullets[2] : '',
    );

    _figType = fig.type;
    _palette = p.effectivePalette;
    _figCaptionCtrl = TextEditingController(text: fig.caption);
    _figUnitCtrl = TextEditingController(text: fig.unit);
    _figSourceCtrl = TextEditingController(text: fig.sourceNote);
    _tableCtrl = TextEditingController(
      text: [
        if (fig.tableHeaders.isNotEmpty) fig.tableHeaders.join(' | '),
        for (final row in fig.tableRows) row.join(' | '),
      ].join('\n'),
    );

    _pointRows = [
      for (final pt in fig.points)
        _EditablePointRow(
          label: pt.label,
          valueText: pt.formattedValue,
          highlight: pt.highlight,
        ),
    ];
    if (_pointRows.length < 2) {
      _pointRows.add(
        _EditablePointRow(label: 'Mục A', valueText: '20', highlight: false),
      );
      _pointRows.add(
        _EditablePointRow(label: 'Mục B', valueText: '5,4', highlight: true),
      );
    }
  }

  @override
  void dispose() {
    _mainCtrl.dispose();
    _replyCtrl.dispose();
    _badgeCtrl.dispose();
    _titleCtrl.dispose();
    _b1Ctrl.dispose();
    _b2Ctrl.dispose();
    _b3Ctrl.dispose();
    _figCaptionCtrl.dispose();
    _figUnitCtrl.dispose();
    _figSourceCtrl.dispose();
    _tableCtrl.dispose();
    for (final r in _pointRows) {
      r.dispose();
    }
    super.dispose();
  }

  ScientificFigure _buildLiveFigure() {
    final fallback = widget.post.effectiveFigure;
    final points = _pointRows.map((r) => r.toPoint()).toList();
    final table = _parseTableInput(
      _tableCtrl.text,
      fallbackHeaders: fallback.tableHeaders,
      fallbackRows: fallback.tableRows,
    );

    return fallback.copyWith(
      type: _figType,
      caption: _figCaptionCtrl.text.trim().toUpperCase(),
      unit: _figUnitCtrl.text.trim(),
      sourceNote: _figSourceCtrl.text.trim(),
      points: points,
      tableHeaders: table.headers,
      tableRows: table.rows,
    );
  }

  ({List<String> headers, List<List<String>> rows}) _parseTableInput(
    String raw, {
    required List<String> fallbackHeaders,
    required List<List<String>> fallbackRows,
  }) {
    final lines = raw
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (lines.length < 2) {
      return (headers: fallbackHeaders, rows: fallbackRows);
    }
    final headers = lines.first.split('|').map((e) => e.trim()).toList();
    final rows = lines
        .skip(1)
        .map((l) => l.split('|').map((e) => e.trim()).toList())
        .toList();
    if (headers.length < 2) {
      return (headers: fallbackHeaders, rows: fallbackRows);
    }
    return (headers: headers, rows: rows);
  }

  Future<void> _handleSave() async {
    final bullets = [
      _b1Ctrl.text.trim(),
      _b2Ctrl.text.trim(),
      _b3Ctrl.text.trim(),
    ].where((e) => e.isNotEmpty).toList();

    final updated = widget.post.copyWith(
      mainText: _mainCtrl.text.trim(),
      reply1Text: _replyCtrl.text.trim(),
      cardBadge: _badgeCtrl.text.trim().toUpperCase(),
      cardTitle: _titleCtrl.text.trim(),
      cardBullets: bullets,
      cardPalette: _palette,
      scientificFigure: _buildLiveFigure(),
      clearAiImagePath: true,
    );
    await widget.onSave(updated);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final liveFigure = _buildLiveFigure();
    final spec = CardPaletteSpec.of(_palette);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.94,
        maxChildSize: 0.96,
        minChildSize: 0.65,
        expand: false,
        builder: (_, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 14, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Chỉnh sửa Biểu đồ & Bài viết',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: _handleSave,
                    child: const Text('Lưu & Vẽ lại'),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    _EditorTabBtn(
                      label: 'Biểu đồ & Màu sắc',
                      selected: _sectionTab == 0,
                      onTap: () => setState(() => _sectionTab = 0),
                    ),
                    _EditorTabBtn(
                      label: 'Nội dung chữ & Thẻ',
                      selected: _sectionTab == 1,
                      onTap: () => setState(() => _sectionTab = 1),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: AppColors.border),

            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(18),
                children: [
                  if (_sectionTab == 0) ...[
                    Container(
                      height: 185,
                      decoration: BoxDecoration(
                        gradient: spec.backgroundGradient,
                        color: spec.backgroundGradient == null
                            ? spec.surfaceBox
                            : null,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: spec.border, width: 1.2),
                      ),
                      child: ScientificFigureView(
                        figure: liveFigure,
                        scale: 1.0,
                        palette: spec,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        for (final t in ScientificVisualType.values)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: t == ScientificVisualType.values.last
                                    ? 0
                                    : 6,
                              ),
                              child: ChoiceChip(
                                label: Center(child: Text(t.shortLabel)),
                                selected: _figType == t,
                                selectedColor: AppColors.primary,
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _figType == t
                                      ? Colors.white
                                      : AppColors.inkSecondary,
                                ),
                                showCheckmark: false,
                                onSelected: (_) => setState(() => _figType = t),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: CardPalette.values.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final p = CardPalette.values[idx];
                          final ps = CardPaletteSpec.of(p);
                          final sel = _palette == p;
                          return InkWell(
                            onTap: () => setState(() => _palette = p),
                            borderRadius: BorderRadius.circular(100),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: sel ? ps.swatchColor : AppColors.surface,
                                borderRadius: BorderRadius.circular(100),
                                border: Border.all(
                                  color: sel ? ps.swatchColor : AppColors.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: ps.primary,
                                      border: Border.all(color: Colors.white),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    p.label,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: sel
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
                    const SizedBox(height: 16),

                    if (_figType != ScientificVisualType.table) ...[
                      Row(
                        children: [
                          const _FieldLabel(
                            'Số liệu từng cột / điểm (tự vẽ theo số)',
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: _pointRows.length >= 6
                                ? null
                                : () => setState(() {
                                    _pointRows.add(
                                      _EditablePointRow(
                                        label: 'Mục ${_pointRows.length + 1}',
                                        valueText: '10',
                                        highlight: false,
                                      ),
                                    );
                                  }),
                            icon: const Icon(Icons.add_rounded, size: 17),
                            label: const Text('Thêm cột'),
                          ),
                        ],
                      ),
                      for (var i = 0; i < _pointRows.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 5,
                                child: TextField(
                                  controller: _pointRows[i].labelCtrl,
                                  onChanged: (_) => setState(() {}),
                                  decoration: const InputDecoration(
                                    hintText: 'Nhãn (VD: Lầm tưởng)',
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 3,
                                child: TextField(
                                  controller: _pointRows[i].valueCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  onChanged: (_) => setState(() {}),
                                  decoration: const InputDecoration(
                                    hintText: 'VD: 5,4',
                                    isDense: true,
                                  ),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: 'Nhấn mạnh cột này',
                                onPressed: () => setState(() {
                                  _pointRows[i].highlight =
                                      !_pointRows[i].highlight;
                                }),
                                icon: Icon(
                                  _pointRows[i].highlight
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: _pointRows[i].highlight
                                      ? AppColors.amber
                                      : AppColors.inkMuted,
                                ),
                              ),
                              if (_pointRows.length > 2)
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => setState(() {
                                    final removed = _pointRows.removeAt(i);
                                    removed.dispose();
                                  }),
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: AppColors.danger,
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ] else ...[
                      const _FieldLabel(
                        'Dữ liệu Bảng (dòng đầu = tiêu đề cột, cách nhau bởi dấu |)',
                      ),
                      TextField(
                        controller: _tableCtrl,
                        maxLines: 6,
                        onChanged: (_) => setState(() {}),
                      ),
                    ],

                    const SizedBox(height: 14),
                    const _FieldLabel('Tiêu đề Hình / Bảng'),
                    TextField(
                      controller: _figCaptionCtrl,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel('Đơn vị (phút, %)'),
                              TextField(
                                controller: _figUnitCtrl,
                                onChanged: (_) => setState(() {}),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel('Nguồn dưới hình'),
                              TextField(
                                controller: _figSourceCtrl,
                                onChanged: (_) => setState(() {}),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    const _FieldLabel('Nội dung Bài chính (tối ưu ≤ 450 ký tự)'),
                    TextField(controller: _mainCtrl, maxLines: 5),
                    const SizedBox(height: 16),
                    const _FieldLabel('Reply #1 (Nguồn y khoa & Khuyến cáo)'),
                    TextField(controller: _replyCtrl, maxLines: 4),
                    const SizedBox(height: 16),
                    const _FieldLabel('Nhãn chuyên mục trên thẻ'),
                    TextField(controller: _badgeCtrl),
                    const SizedBox(height: 14),
                    const _FieldLabel('Tiêu đề chính trên thẻ Infographic'),
                    TextField(controller: _titleCtrl, maxLines: 2),
                    const SizedBox(height: 14),
                    const _FieldLabel('3 ý chốt ngắn trên thẻ'),
                    TextField(
                      controller: _b1Ctrl,
                      decoration: const InputDecoration(hintText: 'Ý chốt 1'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _b2Ctrl,
                      decoration: const InputDecoration(hintText: 'Ý chốt 2'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _b3Ctrl,
                      decoration: const InputDecoration(hintText: 'Ý chốt 3'),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditorTabBtn extends StatelessWidget {
  const _EditorTabBtn({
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
        borderRadius: BorderRadius.circular(11),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AppColors.inkSecondary,
        ),
      ),
    );
  }
}
