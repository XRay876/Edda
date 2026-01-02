// import 'package:flutter/material.dart';
// import 'package:edda_app/config/colors.dart';
// import 'package:edda_app/models/article_model.dart';

// class SavedArticlesScreen extends StatefulWidget {
//   const SavedArticlesScreen({Key? key}) : super(key: key);

//   @override
//   _SavedArticlesScreenState createState() => _SavedArticlesScreenState();
// }

// class _SavedArticlesScreenState extends State<SavedArticlesScreen> {
//   // Локальный список сохранённых статей:
//   List<Article> savedArticles = [];

//   // Храним текущую поисковую фразу:
//   String searchQuery = '';

//   @override
//   Widget build(BuildContext context) {
//     // Фильтр по поисковой строке:
//     final filteredArticles = savedArticles.where((article) {
//       final lowerTitle = article.title.toLowerCase();
//       return lowerTitle.contains(searchQuery.toLowerCase());
//     }).toList();

//     return Scaffold(
//       body: SafeArea(
//         child: Column(
//           children: [
//             // 1) Поисковая строка
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFF8F8F8),
//                   borderRadius: BorderRadius.circular(24),
//                   border: Border.all(color: Colors.grey), // <-- Added grey border
//                 ),
//                 child: TextField(
//                   onChanged: (value) {
//                     setState(() => searchQuery = value);
//                   },
//                   decoration: InputDecoration(
//                     hintText: 'Поиск',
//                     border: InputBorder.none,
//                     contentPadding: const EdgeInsets.symmetric(horizontal: 16),
//                     hintStyle: const TextStyle(fontSize: 18),
//                     suffixIcon: Container(
//                       width: 60, 
//                       height: 60, 
//                       alignment: Alignment.center,
//                       child: IconButton(
//                         icon: const Icon(
//                           Icons.search,
//                           color: Colors.black,
//                           size: 40,
//                         ),
//                         onPressed: () {
//                           // Handle search button press if needed
//                         },
//                       ),
//                     ),
//                   ),
//                   style: const TextStyle(fontSize: 18),
//                   textAlignVertical: TextAlignVertical.center,
//                 ),
//               ),
//             ),

//             // 2) Сетка (Grid) сохранённых статей
//             Expanded(
//               child: filteredArticles.isEmpty
//                   ? const Center(child: Text('Нет сохранённых статей'))
//                   : Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 16),
//                       child: Column(
//                         children: [
//                           Expanded(
//                             child: GridView.builder(
//                               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                                 crossAxisCount: 2,
//                                 mainAxisSpacing: 12,
//                                 crossAxisSpacing: 12,
//                                 childAspectRatio: 0.7,
//                               ),
//                               itemCount: filteredArticles.length,
//                               itemBuilder: (context, index) {
//                                 final article = filteredArticles[index];
//                                 return GestureDetector(
//                                   onTap: () {
//                                     // Обработка нажатия на статью, если нужно
//                                   },
//                                   child: Stack(
//                                     children: [
//                                       // 2.1) Фон: картинка
//                                       Positioned.fill(
//                                         child: ClipRRect(
//                                           borderRadius: BorderRadius.circular(16),
//                                           child: Image.network(
//                                             article.imageUrl.isNotEmpty
//                                                 ? article.imageUrl
//                                                 : 'https://via.placeholder.com/200',
//                                             fit: BoxFit.cover,
//                                           ),
//                                         ),
//                                       ),

//                                       // 2.2) Иконка "сохранено" (bookmark) в правом верхнем углу
//                                       Positioned(
//                                         top: 8,
//                                         right: 8,
//                                         child: IconButton(
//                                           icon: const Icon(Icons.bookmark_remove, color: Colors.white),
//                                           onPressed: () {
//                                             setState(() {
//                                               savedArticles.removeAt(index);
//                                             });
//                                           },
//                                         ),
//                                       ),

//                                       // 2.3) Заголовок (title) внизу с затемнением
//                                       Positioned(
//                                         bottom: 0,
//                                         left: 0,
//                                         right: 0,
//                                         child: Container(
//                                           padding: const EdgeInsets.all(8),
//                                           decoration: const BoxDecoration(
//                                             gradient: LinearGradient(
//                                               begin: Alignment.bottomCenter,
//                                               end: Alignment.topCenter,
//                                               colors: [
//                                                 Colors.black54,
//                                                 Colors.transparent,
//                                               ],
//                                             ),
//                                           ),
//                                           child: Text(
//                                             article.title,
//                                             style: const TextStyle(
//                                               color: Colors.white,
//                                               fontSize: 16,
//                                               fontWeight: FontWeight.bold,
//                                             ),
//                                             maxLines: 2,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 );
//                               },
//                             ),
//                           ),
//                           // Add space for navigation bar
//                           const SizedBox(height: kBottomNavigationBarHeight),
//                         ],
//                       ),
//                     ),
//             ),
//           ],
//         ),
//       ),

//       // 3) Кнопка "Добавить по ссылке"
//       floatingActionButton: Padding(
//         padding: const EdgeInsets.only(bottom: kBottomNavigationBarHeight),
//         child: FloatingActionButton(
//           backgroundColor: AppColors.accentPurple,
//           onPressed: _showAddArticleDialog,
//           child: const Icon(Icons.add, color: AppColors.textDark),
//         ),
//       ),
//       floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
//       resizeToAvoidBottomInset: true,
//     );
//   }

//   void _showAddArticleDialog() {
//     final TextEditingController urlController = TextEditingController();
//     final TextEditingController titleController = TextEditingController();
//     final TextEditingController descController = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text('Добавить статью по ссылке'),
//           content: SingleChildScrollView(
//             child: Column(
//               children: [
//                 TextField(
//                   controller: urlController,
//                   decoration: const InputDecoration(labelText: 'URL статьи'),
//                 ),
//                 TextField(
//                   controller: titleController,
//                   decoration: const InputDecoration(labelText: 'Название'),
//                 ),
//                 TextField(
//                   controller: descController,
//                   decoration: const InputDecoration(labelText: 'Описание'),
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('Отмена'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 // Создать новую статью
//                 final newArticle = Article(
//                   id: DateTime.now().toString(),
//                   title: titleController.text.trim(),
//                   description: descController.text.trim(),
//                   imageUrl: urlController.text.trim(),
//                 );
//                 setState(() {
//                   savedArticles.add(newArticle);
//                 });
//                 Navigator.pop(context);
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.accent,
//                 foregroundColor: AppColors.textDark,
//               ),
//               child: const Text('Добавить'),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:edda_app/models/article_model.dart';
import 'package:edda_app/services/article_service.dart';
import 'package:edda_app/utils/image_helper.dart';

class SavedArticlesScreen extends StatefulWidget {
  const SavedArticlesScreen({Key? key}) : super(key: key);

  @override
  State<SavedArticlesScreen> createState() => _SavedArticlesScreenState();
}

class _SavedArticlesScreenState extends State<SavedArticlesScreen> {
  final _svc = ArticleService();
  List<Article> _articles = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final a = await _svc.saved();
    if (mounted) setState(() => _articles = a);
  }

  @override
  Widget build(BuildContext context) {
    final shown = _articles.where((a) =>
        a.title.toLowerCase().contains(_query.toLowerCase())).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _searchBar(),
            Expanded(
              child: shown.isEmpty
                  ? const Center(child: Text('Нет сохранённых статей'))
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.7,
                        ),
                        itemCount: shown.length,
                        itemBuilder: (_, i) => _card(shown[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchBar() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8F8F8),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.grey),
          ),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: 'Поиск',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16),
              suffixIcon: Icon(Icons.search, size: 32),
            ),
          ),
        ),
      );

  Widget _card(Article a) => Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: safeNetworkImage(a.imageUrl),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton(
              icon: const Icon(Icons.bookmark_remove, color: Colors.white),
              onPressed: () async {
                await _svc.remove(a.articleKey);
                await _load();
                if (mounted) setState(() => _articles.removeWhere((e) => e.id == a.id));
              },
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black54, Colors.transparent],
                ),
              ),
              child: Text(
                a.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      );
}
