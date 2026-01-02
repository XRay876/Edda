// import 'package:flutter/material.dart';

// class PreferencesScreen extends StatefulWidget {
//   const PreferencesScreen({Key? key}) : super(key: key);

//   @override
//   _PreferencesScreenState createState() => _PreferencesScreenState();
// }

// class _PreferencesScreenState extends State<PreferencesScreen> {
//   // Interests to display (as in the attached screenshot):
//   final List<String> _allInterests = [
//     'Бизнес',
//     'Технологии',
//     'Новости',
//     'Спорт',
//     'Искусство',
//     'Наука',
//     'Биографии',
//   ];

//   // Currently-selected interests
//   final Set<String> _selectedInterests = {};

//   // Limit selection to 3
//   static const int _maxSelected = 3;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Color(0xFFFFF1EB),
//               Color(0xFFFCEEEA),
//               Color(0xFFECE8FC),
//               Colors.white,
//             ],
//             stops: [0.0, 0.3, 0.6, 1.0],
//           ),
//         ),
//         width: double.infinity,
//         height: double.infinity,
//         // Use Stack to position button at bottom
//         child: SafeArea(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 24.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const SizedBox(height: 32),
//                 // Title
//                 Text(
//                   'Расскажи, что тебе \u2665 интересно?',
//                   style: TextStyle(
//                     fontSize: 24,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 8),

//                 // Subtitle
//                 const Text(
//                   'Выбери до 3 тем',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: Colors.black54,
//                   ),
//                 ),
//                 const SizedBox(height: 32),

//                 // Grid of categories
//                 Expanded(
//                   child: GridView.count(
//                     crossAxisCount: 2,
//                     mainAxisSpacing: 16,
//                     crossAxisSpacing: 16,
//                     childAspectRatio: 3.2, // Made boxes shorter by increasing aspect ratio
//                     children: _allInterests.map((interest) {
//                       final bool isSelected = _selectedInterests.contains(interest);

//                       return InkWell(
//                         onTap: () {
//                           setState(() {
//                             if (!isSelected && _selectedInterests.length < _maxSelected) {
//                               _selectedInterests.add(interest);
//                             } else if (isSelected) {
//                               _selectedInterests.remove(interest);
//                             }
//                           });
//                         },
//                         child: Container(
//                           decoration: BoxDecoration(
//                             color: isSelected ? Colors.black : Colors.white,
//                             borderRadius: BorderRadius.circular(50), // Made boxes round
//                             border: Border.all(
//                               color: isSelected ? Colors.black : Colors.grey.shade300,
//                               width: 1,
//                             ),
//                           ),
//                           alignment: Alignment.center,
//                           child: Text(
//                             interest,
//                             style: TextStyle(
//                               color: isSelected ? Colors.white : Colors.black,
//                               fontSize: 18, // Slightly smaller text
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ),
//                       );
//                     }).toList(),
//                   ),
//                 ),

//                 // Bottom button with padding
//                 Padding(
//                   padding: const EdgeInsets.only(bottom: 24),
//                   child: SizedBox(
//                     width: double.infinity,
//                     height: 56,
//                     child: ElevatedButton(
//                       onPressed: () {
//                         Navigator.pushReplacementNamed(context, '/home');
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.black,
//                         foregroundColor: Colors.white,
//                         textStyle: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                         ),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                       ),
//                       child: const Text('Далее'),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// lib/screens/auth/preferences_screen.dart
import 'package:flutter/material.dart';
import 'package:edda_app/constants/interests.dart';
import 'package:edda_app/models/interest.dart';
import 'package:edda_app/services/user_service.dart';
import 'package:edda_app/screens/home/home_screen.dart';

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({Key? key}) : super(key: key);

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  final _svc = UserService();
  final Set<Interest> _selected = {};
  static const _max = 3;

  bool get _canProceed => _selected.isNotEmpty && _selected.length <= _max;

  Future<void> _save() async {
    await _svc.setInterests(_selected.toList());
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFF1EB),
              Color(0xFFFCEEEA),
              Color(0xFFECE8FC),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                const Text(
                  'Расскажи, что тебе ♥ интересно?',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Выбери до 3 тем', style: TextStyle(fontSize: 16)),
                const SizedBox(height: 32),

                // ---------- grid ----------
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 3.2,
                    children: allInterests.map((i) {
                      final isSel = _selected.contains(i);
                      return InkWell(
                        onTap: () {
                          setState(() {
                            if (isSel) {
                              _selected.remove(i);
                            } else if (_selected.length < _max) {
                              _selected.add(i);
                            }
                          });
                        },
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSel ? Colors.black : Colors.white,
                            borderRadius: BorderRadius.circular(50),
                            border: Border.all(
                              color: isSel ? Colors.black : Colors.grey.shade300,
                            ),
                          ),
                          child: Text(
                            InterestHelper.toRu(i),
                            style: TextStyle(
                              color: isSel ? Colors.white : Colors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // ---------- button ----------
                Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _canProceed ? _save : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Далее',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
