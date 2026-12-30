import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

export '../../theme/app_colors.dart';

/// Every colour the feed screens need. They come from AppColors and the theme of
/// the app (lib/theme), so a new colour there also changes the feed.
class FeedColors {
  final ColorScheme _scheme;
  const FeedColors(this._scheme);

  bool get _dark => _scheme.brightness == Brightness.dark;

  Color get primary => _scheme.primary;
  Color get onPrimary => _scheme.onPrimary;

  /// Filled buttons: the same teal in light and in dark, as on the Animals and
  /// Vaccination pages.
  Color get button => AppColors.primary;
  Color get onButton => Colors.white;

  Color get page => _scheme.surface;
  Color get card => _dark ? _scheme.surfaceContainerHigh : Colors.white;
  Color get text => _scheme.onSurface;
  Color get muted => _scheme.onSurfaceVariant;
  Color get border => _dark ? _scheme.outline : AppColors.border;

  /// Soft box, and the text on it.
  Color get mist => _dark ? _scheme.surfaceContainerHighest : AppColors.mist;
  Color get onMist => _dark ? _scheme.onSurface : AppColors.primaryDark;

  /// The coloured top of the page: teal in light and in dark, as on Home.
  Color get header => AppColors.primary;
  Color get onHeader => AppColors.ivory;
  Color get chosenTab => AppColors.ivory;
  Color get onChosenTab => AppColors.primary;

  // Status colours: always use with an icon and a word. On a dark page the light
  // and the dark one of each pair change places, so the words stay readable.
  Color get good => _dark ? AppColors.healthyTint : AppColors.healthyText;
  Color get goodTint => _dark ? AppColors.healthyText : AppColors.healthyTint;
  Color get caution => AppColors.cautionText;
  Color get cautionTint => AppColors.cautionTint;

  /// Dark orange: feed that is getting low. Red ([risk]) is for feed that is finished.
  Color get warning => _dark ? AppColors.cautionTint : AppColors.cautionSolid;
  Color get risk => _dark ? AppColors.riskTint : AppColors.riskText;
  Color get riskTint => _dark ? AppColors.riskText : AppColors.riskTint;

  /// Red when it is finished, orange when it is low, else [fine].
  Color forStock({required bool low, required int? days, required Color fine}) =>
      !low ? fine : ((days ?? 0) <= 0 ? risk : warning);
}

extension FeedColorsOf on BuildContext {
  FeedColors get colors => FeedColors(Theme.of(this).colorScheme);
}
