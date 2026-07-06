import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Race / activity category, matches API_CONTRACT.md `category` enum.
enum RaceCategory { steps, pages, gym, mixed }

extension RaceCategoryX on RaceCategory {
  String get wireValue => switch (this) {
        RaceCategory.steps => 'steps',
        RaceCategory.pages => 'pages',
        RaceCategory.gym => 'gym',
        RaceCategory.mixed => 'mixed',
      };

  static RaceCategory fromWire(String value) => switch (value) {
        'steps' => RaceCategory.steps,
        'pages' => RaceCategory.pages,
        'gym' => RaceCategory.gym,
        'mixed' => RaceCategory.mixed,
        _ => RaceCategory.mixed,
      };

  String get label => switch (this) {
        RaceCategory.steps => 'Steps',
        RaceCategory.pages => 'Pages',
        RaceCategory.gym => 'Gym',
        RaceCategory.mixed => 'Mixed',
      };

  String get icon => switch (this) {
        RaceCategory.steps => '👟',
        RaceCategory.pages => '📖',
        RaceCategory.gym => '💪',
        RaceCategory.mixed => '🌀',
      };

  /// Default tile color per category (backend also sends `tileColor`; this is
  /// the client fallback per API_CONTRACT.md).
  Color get tileColor => switch (this) {
        RaceCategory.steps => AppColors.stepsTile,
        RaceCategory.pages => AppColors.pagesTile,
        RaceCategory.gym => AppColors.gymTile,
        RaceCategory.mixed => AppColors.mixedTile,
      };
}

/// Race duration, matches API_CONTRACT.md `duration` enum.
enum RaceDuration { threeDays, oneWeek, twoWeeks }

extension RaceDurationX on RaceDuration {
  String get wireValue => switch (this) {
        RaceDuration.threeDays => '3_days',
        RaceDuration.oneWeek => '1_week',
        RaceDuration.twoWeeks => '2_weeks',
      };

  String get label => switch (this) {
        RaceDuration.threeDays => '3 days',
        RaceDuration.oneWeek => '1 week',
        RaceDuration.twoWeeks => '2 weeks',
      };
}

/// Who can join a race, matches API_CONTRACT.md `joinPolicy` enum.
enum JoinPolicy { friends, classGroup, team, public }

extension JoinPolicyX on JoinPolicy {
  String get wireValue => switch (this) {
        JoinPolicy.friends => 'friends',
        JoinPolicy.classGroup => 'class',
        JoinPolicy.team => 'team',
        JoinPolicy.public => 'public',
      };

  String get label => switch (this) {
        JoinPolicy.friends => 'Friends',
        JoinPolicy.classGroup => 'Class',
        JoinPolicy.team => 'Team',
        JoinPolicy.public => 'Public',
      };

  String get icon => switch (this) {
        JoinPolicy.friends => '👯',
        JoinPolicy.classGroup => '🎓',
        JoinPolicy.team => '💼',
        JoinPolicy.public => '🌍',
      };
}

/// User mood, drives the hero avatar's eye height + mood badge.
enum Mood { happy, fired, sleepy }

extension MoodX on Mood {
  static Mood fromWire(String value) => switch (value) {
        'happy' => Mood.happy,
        'fired' => Mood.fired,
        'sleepy' => Mood.sleepy,
        _ => Mood.happy,
      };
}

/// Bottom-nav / nav-rail destinations, in the order the design spec lists.
enum AppTab { home, races, ranks, friends, profile }

extension AppTabX on AppTab {
  String get label => switch (this) {
        AppTab.home => 'Home',
        AppTab.races => 'Races',
        AppTab.ranks => 'Ranks',
        AppTab.friends => 'Friends',
        AppTab.profile => 'Profile',
      };

  String get icon => switch (this) {
        AppTab.home => '🏠',
        AppTab.races => '🏁',
        AppTab.ranks => '🏆',
        AppTab.friends => '👥',
        AppTab.profile => '🙂',
      };
}

/// Breakpoints for the responsive layout (see DESIGN_SPEC.md "Wide layout").
class Breakpoints {
  Breakpoints._();
  static const double navRail = 600;
  static const double friendsColumn = 1000;
}
