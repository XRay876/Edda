// import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Обычный PageScrollPhysics, но отдаём наружу скорость скролла.
class VelocityPageScrollPhysics extends PageScrollPhysics {
  const VelocityPageScrollPhysics({ScrollPhysics? parent})
      : super(parent: parent);

  @override
  VelocityPageScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      VelocityPageScrollPhysics(parent: buildParent(ancestor));
}
