import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/app_models.dart';
import 'card_palette_spec.dart';
import 'scientific_figure_view.dart';

class InfographicCard extends StatelessWidget {
  const InfographicCard({
    super.key,
    required this.post,
    required this.settings,
    this.borderRadius = 24,
  });

  final ThreadPost post;
  final StudioSettings settings;
  final double borderRadius;

  static Future<Uint8List> capturePng(
    GlobalKey boundaryKey, {
    double pixelRatio = 3.0,
  }) async {
    final context = boundaryKey.currentContext;
    if (context == null) {
      throw Exception('Không thể chụp thẻ Infographic lúc này.');
    }
    final boundary = context.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw Exception('Không thể xuất định dạng PNG.');
    }
    return byteData.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    final spec = CardPaletteSpec.of(post.effectivePalette);

    return AspectRatio(
      aspectRatio: 3 / 4,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: spec.backgroundGradient,
          color: spec.backgroundGradient == null ? spec.background : null,
          border: Border.all(color: spec.border, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: spec.isDark ? 0.18 : 0.06),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scale = (constraints.maxWidth / 340).clamp(0.72, 1.35);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top signature two-tone publication accent stripe
                Container(
                  height: 5.5 * scale,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [spec.primary, spec.secondary],
                    ),
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      18 * scale,
                      14 * scale,
                      18 * scale,
                      12 * scale,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category pill badge
                        Row(
                          children: [
                            Flexible(
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10 * scale,
                                  vertical: 4.5 * scale,
                                ),
                                decoration: BoxDecoration(
                                  color: spec.badgeBg,
                                  borderRadius: BorderRadius.circular(100),
                                  border: Border.all(color: spec.badgeBorder),
                                ),
                                child: Text(
                                  post.cardBadge.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.beVietnamPro(
                                    fontSize: 9.2 * scale,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                    color: spec.badgeFg,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 8 * scale),
                            Icon(
                              Icons.verified_outlined,
                              size: 14 * scale,
                              color: spec.primary.withValues(alpha: 0.8),
                            ),
                          ],
                        ),

                        SizedBox(height: 9 * scale),

                        // Crisp Vietnamese Headline
                        Text(
                          post.cardTitle,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.beVietnamPro(
                            fontSize: 17.8 * scale,
                            height: 1.24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: spec.ink,
                          ),
                        ),

                        SizedBox(height: 9 * scale),

                        // Center Scientific Data Figure Frame
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: spec.surfaceBox,
                              borderRadius: BorderRadius.circular(14 * scale),
                              border: Border.all(
                                color: spec.border.withValues(alpha: 0.9),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: _buildCenterVisual(spec, scale),
                          ),
                        ),

                        SizedBox(height: 9 * scale),

                        // 3 Takeaways Box
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 12 * scale,
                            vertical: 9 * scale,
                          ),
                          decoration: BoxDecoration(
                            color: spec.surfaceBox,
                            borderRadius: BorderRadius.circular(13 * scale),
                            border: Border.all(color: spec.border),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var i = 0;
                                  i < post.cardBullets.take(3).length;
                                  i++)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: i ==
                                            post.cardBullets.take(3).length - 1
                                        ? 0
                                        : 5.5 * scale,
                                  ),
                                  child: _buildBulletRow(
                                    post.cardBullets[i],
                                    spec: spec,
                                    scale: scale,
                                  ),
                                ),
                            ],
                          ),
                        ),

                        SizedBox(height: 9 * scale),

                        // Signature Brand Footer (@bsngocyhgt)
                        Container(
                          padding: EdgeInsets.only(top: 8 * scale),
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: spec.border)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8 * scale,
                                  vertical: 3 * scale,
                                ),
                                decoration: BoxDecoration(
                                  color: spec.badgeBg,
                                  borderRadius: BorderRadius.circular(7 * scale),
                                ),
                                child: Text(
                                  settings.handle,
                                  style: GoogleFonts.beVietnamPro(
                                    fontSize: 10.8 * scale,
                                    fontWeight: FontWeight.w800,
                                    color: spec.badgeFg,
                                  ),
                                ),
                              ),
                              SizedBox(width: 8 * scale),
                              Expanded(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Icon(
                                      Icons.medical_information_outlined,
                                      size: 12.2 * scale,
                                      color: spec.inkMuted,
                                    ),
                                    SizedBox(width: 4 * scale),
                                    Flexible(
                                      child: Text(
                                        settings.authorFooter,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.right,
                                        style: GoogleFonts.beVietnamPro(
                                          fontSize: 9.6 * scale,
                                          fontWeight: FontWeight.w600,
                                          color: spec.inkSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCenterVisual(CardPaletteSpec spec, double scale) {
    final path = post.aiImagePath;
    if (path != null && path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) {
        return Image.file(file, fit: BoxFit.cover);
      }
    }
    return ScientificFigureView(
      figure: post.effectiveFigure,
      scale: scale,
      palette: spec,
    );
  }

  Widget _buildBulletRow(
    String text, {
    required CardPaletteSpec spec,
    required double scale,
  }) {
    final lower = text.trim().toLowerCase();
    final isMythStatement = lower.startsWith('hiểu lầm') ||
        lower.startsWith('sai:') ||
        lower.startsWith('không nên');

    final badgeBg = isMythStatement
        ? spec.secondary.withValues(alpha: 0.16)
        : spec.badgeBg;
    final badgeFg = isMythStatement ? spec.secondary : spec.primary;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(top: 1.5 * scale),
          width: 14 * scale,
          height: 14 * scale,
          decoration: BoxDecoration(shape: BoxShape.circle, color: badgeBg),
          child: Icon(
            isMythStatement ? Icons.close_rounded : Icons.check_rounded,
            size: 10 * scale,
            color: badgeFg,
          ),
        ),
        SizedBox(width: 7.5 * scale),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.beVietnamPro(
              fontSize: 10.6 * scale,
              height: 1.32,
              fontWeight: FontWeight.w500,
              color: spec.ink,
            ),
          ),
        ),
      ],
    );
  }
}
