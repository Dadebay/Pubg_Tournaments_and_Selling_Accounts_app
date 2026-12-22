import 'dart:math' as math;

import 'package:flutter/rendering.dart';

/// A grid of cards that never falls to ONE column on a phone.
///
/// `SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 320)` gives a single column when the
/// width is 334 dp or less. A Galaxy S21 (and any phone with the "Screen zoom" turned up) is about 360 dp
/// wide, so after the 16 dp side padding it got one huge card per row, while a 390 dp phone got two.
/// Here the column count is `width / targetWidth`, but never below [minColumns]; a tablet still gets
/// 3 or more columns.
class AdaptiveGridDelegate extends SliverGridDelegate {
  const AdaptiveGridDelegate({
    required this.childAspectRatio,
    this.mainAxisSpacing = 0,
    this.crossAxisSpacing = 0,
    this.minColumns = 2,
    this.targetWidth = 300,
  });

  final double childAspectRatio;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final int minColumns;
  final double targetWidth;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final columns = math.max(minColumns, (constraints.crossAxisExtent / targetWidth).floor());
    final usable = constraints.crossAxisExtent - crossAxisSpacing * (columns - 1);
    final childCross = usable / columns;
    final childMain = childCross / childAspectRatio;
    return SliverGridRegularTileLayout(
      crossAxisCount: columns,
      mainAxisStride: childMain + mainAxisSpacing,
      crossAxisStride: childCross + crossAxisSpacing,
      childMainAxisExtent: childMain,
      childCrossAxisExtent: childCross,
      reverseCrossAxis: axisDirectionIsReversed(constraints.crossAxisDirection),
    );
  }

  @override
  bool shouldRelayout(AdaptiveGridDelegate old) =>
      old.childAspectRatio != childAspectRatio ||
      old.mainAxisSpacing != mainAxisSpacing ||
      old.crossAxisSpacing != crossAxisSpacing ||
      old.minColumns != minColumns ||
      old.targetWidth != targetWidth;
}
