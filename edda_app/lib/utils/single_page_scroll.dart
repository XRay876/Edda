import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/widgets.dart';

bool get _isMobile {
  // If we're in a try-catch, we can safely use Platform checks.
  // If on the web, or any exception, we handle that below.
  try {
    if (Platform.isAndroid || Platform.isIOS) {
      return true;
    }
  } catch (_) {
    // We get here if we're on web or a platform where Platform.* is not supported
  }

  // If kIsWeb is true, we consider it "desktop-like" for this purpose.
  // Or you can treat web as mobile if you prefer.
  if (kIsWeb) return false;
  return !(defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux);
}

/// Prevents skipping multiple pages in a single fling.
/// On mobile: no special wheel/offset damping.
/// On desktop: slow down wheel offsets so user can't skip multiple pages at once.
class SinglePageScrollPhysics extends ScrollPhysics {
  const SinglePageScrollPhysics({ScrollPhysics? parent}) : super(parent: parent);

  @override
  SinglePageScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return SinglePageScrollPhysics(parent: buildParent(ancestor));
  }

  /// This method is called every time a user scrolls with mouse/trackpad/wheel 
  /// or drags on touch, *before* the ballistic (fling) simulation.
  ///
  /// We override it to reduce wheel offsets on desktop, so you can't jump multiple
  /// pages in one big scroll step.
  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    // Let the parent physics process it first (in case it has its own logic).
    final parentOffset = super.applyPhysicsToUserOffset(position, offset);

    // If on mobile, don't scale the offset (use normal offset).
    if (_isMobile) {
      return parentOffset;
    }
    // If on desktop/laptop/web, scale it down (e.g. 0.1)
    return parentOffset * 0.1;
  }

  /// Called when the user stops dragging and the system starts a fling or ballistic simulation.
  /// Here we force only +/-1 page no matter how big the velocity is.
  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    // If the user is not flinging (or out of range, or velocity is too small),
    // fallback to normal ballistic simulation:
    if ((velocity.abs() < minFlingVelocity) || position.outOfRange) {
      return super.createBallisticSimulation(position, velocity);
    }

    // We calculate the "target page" ourselves, ensuring only +/- 1 page.
    // final double targetPixels = _getTargetPixels(position, velocity);

    // // If we're already essentially at that target, let parent handle it (or do nothing).
    // const double tolerance = 1e-3;
    // if ((targetPixels - position.pixels).abs() < tolerance) {
    //   return null;
    // }

    // // Otherwise, create a spring simulation that goes exactly to targetPixels.
    // return ScrollSpringSimulation(
    //   spring,
    //   position.pixels,
    //   targetPixels,
    //   velocity,
    //   tolerance: toleranceFor(position),
    // );

    final pageSize = position.viewportDimension;
    final fractionalPage = position.pixels / pageSize;

    int targetPage;
    if (velocity > 0) {
      targetPage = fractionalPage.floor() + 1;
    } else {
      targetPage = fractionalPage.ceil() - 1;
    }
    if (targetPage < 0) targetPage = 0;

    return ScrollSpringSimulation(
      spring,
      position.pixels,
      targetPage * pageSize,
      velocity,
      tolerance: toleranceFor(position),
    );
  }

  // double _getTargetPixels(ScrollMetrics position, double velocity) {
  //   // The height of 1 "page" in PageView (viewportFraction=1 for vertical).
  //   final double pageSize = position.viewportDimension;

  //   // Current fractional page offset:
  //   final double currentFractionalPage = position.pixels / pageSize;

  //   // If velocity > 0 => next page index; if velocity < 0 => previous page index.
  //   int nextPage = currentFractionalPage.round();
  //   if (velocity > 0) {
  //     nextPage = currentFractionalPage.floor() + 1;
  //   } else {
  //     nextPage = currentFractionalPage.ceil() - 1;
  //   }

  //   // Prevent negative pages if user is at the first page.
  //   if (nextPage < 0) nextPage = 0;

  //   // Return the exact pixel offset that corresponds to that page index.
  //   return nextPage * pageSize;
  // }
}
