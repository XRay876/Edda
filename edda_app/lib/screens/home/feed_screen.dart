// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import 'package:edda_app/controllers/feed_controller.dart';
// import 'package:edda_app/services/article_service.dart';
// import 'package:edda_app/widgets/article_card.dart';
// // import 'package:edda_app/utils/velocity_page_physics.dart';
// import 'package:edda_app/utils/single_page_scroll.dart';

// class FeedScreen extends StatelessWidget {
//   const FeedScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider(
//       create: (_) => FeedController(ArticleService())..init(),
//       builder: (_, __) => const _FeedView(),
//     );
//   }
// }

// class _FeedView extends StatefulWidget {
//   const _FeedView();

//   @override
//   State<_FeedView> createState() => _FeedViewState();
// }

// class _FeedViewState extends State<_FeedView> {
//   final _pageController = PageController();
//   DateTime _lastTime = DateTime.now();

//   @override
//   void dispose() {
//     context.read<FeedController>().disposeController();
//     _pageController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F8F8),
//       body: Consumer<FeedController>(
//         builder: (_, feed, __) {
//           if (feed.ids.isEmpty) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           return PageView.builder(
//             controller: _pageController,
//             scrollDirection: Axis.vertical,
//             physics: const SinglePageScrollPhysics(),   
//             // physics: const VelocityPageScrollPhysics(),
//             itemCount: feed.ids.length,
//             onPageChanged: (index) {
//               // приблизительная «скорость» — за сколько секунд перелистнули страницу
//               final now = DateTime.now();
//               final dt  = now.difference(_lastTime).inMilliseconds / 1000;
//               _lastTime = now;
//               final velocity = dt == 0 ? 0 : 1 / dt;   // стр/сек (0‑4 обычно)

//               feed.onPageChanged(index, velocity.clamp(0.0, 4.0).toDouble());
//             },
//             itemBuilder: (_, i) {
//               final id = feed.ids[i];
//               return ArticleCard(
//                 key        : ValueKey(id),
//                 article    : feed[id],
//                 onSave     : () {},
//                 onShare    : () {},
//                 onReadMore : () {},
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:edda_app/controllers/feed_controller.dart';
import 'package:edda_app/services/article_service.dart';
import 'package:edda_app/widgets/article_card.dart';
import 'package:edda_app/utils/single_page_scroll.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create : (_) => FeedController(ArticleService())..init(),
      builder: (_, __) => const _FeedView(),
    );
  }
}

class _FeedView extends StatefulWidget {
  const _FeedView();

  @override
  State<_FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends State<_FeedView> {
  final _svc = ArticleService();
  final _pageController = PageController();
  DateTime _lastTime    = DateTime.now();

  @override
  void dispose() {
    context.read<FeedController>().disposeController();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: Consumer<FeedController>(
        builder: (_, feed, __) {
          // ---------- ошибка ----------
          if (feed.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Не удалось загрузить ленту.\n${feed.error}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: feed.loading ? null : feed.retry,
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            );
          }

          // ---------- прогресс ----------
          if (feed.ids.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // ---------- лента ----------
          return PageView.builder(
            controller     : _pageController,
            scrollDirection: Axis.vertical,
            physics        : const SinglePageScrollPhysics(),
            itemCount      : feed.ids.length,
            onPageChanged  : (index) {
              final now      = DateTime.now();
              final seconds  = now.difference(_lastTime).inMilliseconds / 1000;
              _lastTime      = now;
              final velocity = seconds == 0 ? 0 : 1 / seconds;
              feed.onPageChanged(index, velocity.clamp(0.0, 4.0).toDouble());
            },
            itemBuilder: (_, i) {
              final id   = feed.ids[i];
              final art  = feed[id];
              return ArticleCard(
                key     : ValueKey(id),
                article : art,
                onSave  : () async {
                  if (art.isSaved) {
                    await _svc.remove(art.articleKey);
                    setState(() => art.isSaved = false);
                  } else {
                    await _svc.save(art);
                    setState(() => art.isSaved = true);
                  }
                },
                onShare   : () {},
                onReadMore: () {},
              );
            },
          );
        },
      ),
    );
  }
}
