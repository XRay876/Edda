import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:edda_app/models/article_model.dart';
import 'package:edda_app/config/svg_icons.dart';
import 'package:edda_app/utils/image_helper.dart';

class ArticleCard extends StatefulWidget {
  const ArticleCard({
    super.key,
    required this.article,
    required this.onSave,
    required this.onShare,
    required this.onReadMore,
  });

  final Article article;
  final Future<void> Function() onSave;
  final VoidCallback onShare;
  final VoidCallback onReadMore;

  @override
  State<ArticleCard> createState() => _ArticleCardState();
}

class _ArticleCardState extends State<ArticleCard>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  // ---------- helpers ------------------------------------------------------

  /// Надёжный рендер обложки: если `url` пустой или запрос не удался —
  /// показываем простую серую заглушку с иконкой.
  Widget _cover(String url, double h) =>
    safeNetworkImage(url, height: h, width: double.infinity);

  // Widget _placeholder(double height) => Container(
  //       height: height,
  //       color : Colors.grey[300],
  //       alignment: Alignment.center,
  //       child: const Icon(Icons.image_not_supported_outlined, size: 48),
  //     );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final a           = widget.article;
    final title       = a.title.isEmpty       ? 'Без названия'        : a.title;
    final description = a.description.isEmpty ? 'Описание недоступно' : a.description;

    return Material(
      color: Colors.transparent,
      child: Container(
        color: const Color(0xFFF8F8F8),
        child: LayoutBuilder(
          builder: (ctx, constraints) {
            final available = constraints.maxHeight - 150;
            final imgH      = available * .5;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _cover(a.imageUrl, imgH),

                SizedBox(
                  height: available * .5,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24.0, 40.0, 24.0, 16.0),
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 90),
                              child: Text(
                                title,
                                style: const TextStyle(
                                  fontSize  : 28,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.only(right: 90),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    description,
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(height: 12),
                                  _ReadMore(onTap: () {
                                    a.isReadMore = true;
                                    widget.onReadMore();
                                  }),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Column(
                            children: [
                              IconButton(
                                onPressed: () async {
                                  await widget.onSave();
                                  setState((){});         
                                },
                                icon: SvgPicture.string(
                                  widget.article.isSaved
                                      ? SvgIcons.saveActive
                                      : SvgIcons.saveInactive,
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  a.isShared = true;
                                  widget.onShare();
                                },
                                icon:
                                    SvgPicture.string(SvgIcons.repostInactive),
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
}

// ---------------------------------------------------------------------------
// «Подробнее»
// ---------------------------------------------------------------------------

class _ReadMore extends StatefulWidget {
  const _ReadMore({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_ReadMore> createState() => _ReadMoreState();
}

class _ReadMoreState extends State<_ReadMore> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = _pressed
        ? Colors.grey[800]
        : _hover
            ? Colors.grey[600]
            : Colors.grey;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTapDown : (_) => setState(() => _pressed = true),
        onTapUp   : (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap     : widget.onTap,
        child: Text(
          'Подробнее',
          style: TextStyle(
            fontSize: 15,
            color: color,
            decoration        : TextDecoration.underline,
            decorationThickness: .5,
          ),
        ),
      ),
    );
  }
}
