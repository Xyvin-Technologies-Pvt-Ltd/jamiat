import 'package:flutter/material.dart';

/// Tour target keys for the bottom-nav tabs, owned by one `NavBar`.
class MainTourTargets {
  /// Indexed by page: Home, Donate, Market, Profile.
  final navItems = List.generate(
    4,
    (i) => GlobalKey(debugLabel: 'tour_nav_$i'),
  );

  final homeBell = GlobalKey(debugLabel: 'tour_home_bell');
  final homeContributions = GlobalKey(debugLabel: 'tour_home_contributions');
  final homeQuickAccess = GlobalKey(debugLabel: 'tour_home_quick_access');
  final homeCampaigns = GlobalKey(debugLabel: 'tour_home_campaigns');

  final donateSearch = GlobalKey(debugLabel: 'tour_donate_search');
  final donateCategories = GlobalKey(debugLabel: 'tour_donate_categories');
  final donateMenu = GlobalKey(debugLabel: 'tour_donate_menu');

  final marketSearch = GlobalKey(debugLabel: 'tour_market_search');
  final marketMenu = GlobalKey(debugLabel: 'tour_market_menu');

  final profileHeader = GlobalKey(debugLabel: 'tour_profile_header');
  final profileQr = GlobalKey(debugLabel: 'tour_profile_qr');
  final profileMenu = GlobalKey(debugLabel: 'tour_profile_menu');
}

/// Hands [MainTourTargets] to the tab pages.
///
/// A page opened as its own route has no scope above it, so [maybeOf] returns
/// null there and the same key is never mounted twice.
class MainTourScope extends InheritedWidget {
  const MainTourScope({super.key, required this.targets, required super.child});

  final MainTourTargets targets;

  static MainTourTargets? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MainTourScope>()?.targets;

  @override
  bool updateShouldNotify(MainTourScope oldWidget) =>
      targets != oldWidget.targets;
}
