import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/features/practice_path/domain/practice_path.dart';
import 'package:flutter/material.dart';

/// Constants used in the HomeScreen
class HomeScreenConstants {
  // UI Dimensions
  static const double topBarHorizontalPadding = 16.0;
  static const double topBarVerticalPadding = 8.0;
  static const double titleFontSize = 22.0;
  static const double notificationIconSize = 28.0;
  static const double iconSpacing = 16.0;
  static const double avatarRadius = 16.0;
  static const double profileIconSize = 32.0;
  static const double bodyHorizontalPadding = 16.0;
  static const double bodyVerticalPadding = 8.0;

  /// Material 3 [SearchBar] default height (min 48dp touch target for UX).
  static const double searchBarHeight = 56.0;
  static const double searchBarHorizontalPadding = 16.0;
  static const BoxConstraints searchBarConstraints = BoxConstraints(
    minHeight: searchBarHeight,
    maxHeight: searchBarHeight,
  );
  static const double cardSpacing = 16.0;

  /// The four thoughts card's share of the space between the app bar and the
  /// tabs. What's left holds today's practice with its button, and the counts
  /// of refuge, bodhicitta, the mandala offering, Vajrasattva and guru yoga.
  static const double fourThoughtsHeightShare =
      practicePathIsOn
          ? 0.68
          : Brand.featureBodhicitta
          ? 0.28
          : Brand.featureGuruYoga
          ? 0.32
          : Brand.featureMandala
          ? 0.36
          : Brand.featureVajrasattva
          ? 0.44
          : Brand.featureRefuge
          ? 0.62
          : 0.68;
  static const double emptyStatePadding = 32.0;
  static const double errorIconSize = 48.0;
  static const double errorSpacing = 16.0;
  static const double errorTextSpacing = 8.0;

  // Text Content
  static const String defaultDuration = '1-2 min';
  static const String errorMessage = 'Failed to load featured day content';
  static const String retryButtonText = 'Retry';

  // Timer Configuration
  static const Duration dayCheckInterval = Duration(minutes: 15);

  // Card Indices
  static const int verseCardIndex = 0;
  static const int scriptureCardIndex = 1;
  static const int meditationCardIndex = 2;

  // Private constructor to prevent instantiation
  HomeScreenConstants._();
}
