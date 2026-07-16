/// Design token: spacing scale.
/// Use these values for all padding, margin, and gap sizes.
/// Never use raw numeric literals — always use [AppSpacing.*].
abstract final class AppSpacing {
  // Base 4-point grid
  static const double xs2 = 2.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xl2 = 24.0;
  static const double xl3 = 32.0;
  static const double xl4 = 40.0;
  static const double xl5 = 48.0;
  static const double xl6 = 64.0;
  static const double xl7 = 80.0;
  static const double xl8 = 96.0;

  // Semantic aliases
  static const double cardPadding = lg;
  static const double screenPadding = lg;
  static const double sectionGap = xl3;
  static const double itemGap = sm;
  static const double iconGap = sm;
  static const double formFieldGap = lg;
  static const double bottomNavHeight = 72.0;
  static const double fabSize = 56.0;
  static const double listItemHeight = 64.0;
  static const double inputHeight = 56.0;
  static const double chipHeight = 36.0;
  static const double avatarSize = 40.0;
  static const double iconSize = 24.0;
  static const double iconSizeLg = 32.0;
  static const double iconSizeSm = 18.0;
}
