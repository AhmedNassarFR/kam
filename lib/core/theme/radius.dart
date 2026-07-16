import 'package:flutter/material.dart';

/// Design token: border radius scale.
/// Never use raw [BorderRadius] literals — always use [AppRadius.*].
abstract final class AppRadius {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xl2 = 24.0;
  static const double xl3 = 32.0;
  static const double full = 100.0;

  // BorderRadius helpers
  static final BorderRadius xsAll = BorderRadius.circular(xs);
  static final BorderRadius smAll = BorderRadius.circular(sm);
  static final BorderRadius mdAll = BorderRadius.circular(md);
  static final BorderRadius lgAll = BorderRadius.circular(lg);
  static final BorderRadius xlAll = BorderRadius.circular(xl);
  static final BorderRadius xl2All = BorderRadius.circular(xl2);
  static final BorderRadius xl3All = BorderRadius.circular(xl3);
  static final BorderRadius fullAll = BorderRadius.circular(full);

  // Semantic aliases
  static final BorderRadius card = lgAll;
  static final BorderRadius button = mdAll;
  static final BorderRadius input = mdAll;
  static final BorderRadius chip = fullAll;
  static final BorderRadius dialog = xl2All;
  static final BorderRadius bottomSheet = BorderRadius.only(
    topLeft: Radius.circular(xl2),
    topRight: Radius.circular(xl2),
  );
  static final BorderRadius avatar = fullAll;
  static final BorderRadius categoryBadge = smAll;
}
