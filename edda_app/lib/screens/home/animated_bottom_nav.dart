import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
// import 'package:edda_app/config/colors.dart';
import 'package:edda_app/config/svg_icons.dart';

class AnimatedBottomNav extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onItemSelected;

  const AnimatedBottomNav({
    Key? key,
    required this.currentIndex,
    required this.onItemSelected,
  }) : super(key: key);

  @override
  _AnimatedBottomNavState createState() => _AnimatedBottomNavState();
}

class _AnimatedBottomNavState extends State<AnimatedBottomNav> 
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  final List<double> _scales = [1.0, 1.0, 1.0]; // Track scale for each button
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = Tween<double>(begin: widget.currentIndex.toDouble(), end: widget.currentIndex.toDouble())
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(AnimatedBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      final newStart = _animation.value;
      final newEnd = widget.currentIndex.toDouble();
      _animation = Tween<double>(begin: newStart, end: newEnd)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
      _controller.forward(from: 0.0);
    }
  }

  Widget _getIcon(int index, bool isSelected) {
    String svgData;
    switch (index) {
      case 0:
        svgData = isSelected ? SvgIcons.bookmarkActive : SvgIcons.bookmarkInactive;
        break;
      case 1:
        svgData = isSelected ? SvgIcons.homeActive : SvgIcons.homeInactive;
        break;
      case 2:
        svgData = isSelected ? SvgIcons.profileActive : SvgIcons.profileInactive;
        break;
      default:
        throw Exception('Invalid index');
    }
    return SvgPicture.string(svgData);
  }

  Widget _buildNavItem(int index, bool isSelected) {
    return GestureDetector(
      onTap: () => widget.onItemSelected(index),
      child: Container(
        width: 60,
        height: 60,
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: _scales[index], end: _scales[index]),
            duration: const Duration(milliseconds: 100),
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: child,
              );
            },
            child: _getIcon(index, isSelected),
          ),
        ),
      ),
      onTapDown: (_) => setState(() => _scales[index] = 0.8),
      onTapUp: (_) => setState(() => _scales[index] = 1.0),
      onTapCancel: () => setState(() => _scales[index] = 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Color(0xFFF8F8F8),
        border: Border(
          top: BorderSide(
            color: Color.fromARGB(255, 0, 0, 0),
            width: 1.2,
          ),
        ),
      ),
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Stack(
            children: [
              Positioned.fill(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(3, (i) {
                    final isSelected = (i == widget.currentIndex);
                    return _buildNavItem(i, isSelected);
                  }),
                ),
              ),
              // "Пузырёк"
              // Positioned(
              //   // Рассчитываем позицию «пузырька»
              //   left: _bubbleLeft(context, _animation.value),
              //   bottom: 5,
              //   child: Container(
              //     width: 60, height: 60,
              //     decoration: BoxDecoration(
              //       color: AppColors.accentPurple.withOpacity(0.2),
              //       borderRadius: BorderRadius.circular(30),
              //     ),
              //   ),
              // ),
            ],
          );
        },
      ),
    );
  }

  // double _bubbleLeft(BuildContext context, double animValue) {
  //   final screenWidth = MediaQuery.of(context).size.width;
  //   final sectionWidth = screenWidth / 3;
  //   final bubbleCenter = (animValue + 0.5) * sectionWidth;
  //   return bubbleCenter - 30; // половина от width=60
  // }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
