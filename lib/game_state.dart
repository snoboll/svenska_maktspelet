import 'package:flutter/material.dart';
import 'dart:math';

class Party {
  final String name;
  final String abbreviation;
  int mandates;
  final Color color;

  Party({
    required this.name,
    required this.abbreviation,
    required this.mandates,
    required this.color,
  });
}

class GameState {
  static final GameState _instance = GameState._internal();
  factory GameState() => _instance;
  GameState._internal();

  late final Party playerParty;

  final List<Party> parties = [
    Party(
      name: 'Socialdemokraterna',
      abbreviation: 'S',
      mandates: 100,
      color: const Color(0xFFE81B23),
    ),
    Party(
      name: 'Sverigedemokraterna',
      abbreviation: 'SD',
      mandates: 62,
      color: const Color(0xFFFFD700),
    ),
    Party(
      name: 'Moderaterna',
      abbreviation: 'M',
      mandates: 70,
      color: const Color(0xFF52B4E9),
    ),
    Party(
      name: 'Vänsterpartiet',
      abbreviation: 'V',
      mandates: 28,
      color: const Color(0xFFDA291C),
    ),
    Party(
      name: 'Centerpartiet',
      abbreviation: 'C',
      mandates: 31,
      color: const Color(0xFF007A37),
    ),
    Party(
      name: 'Kristdemokraterna',
      abbreviation: 'KD',
      mandates: 22,
      color: const Color(0xFF00529C),
    ),
    Party(
      name: 'Liberalerna',
      abbreviation: 'L',
      mandates: 20,
      color: const Color(0xFF006AB3),
    ),
    Party(
      name: 'Miljöpartiet',
      abbreviation: 'MP',
      mandates: 16,
      color: const Color(0xFF83C139),
    ),
  ];

  void setPlayerParty(String partyName) {
    playerParty = parties.firstWhere((p) => p.name == partyName);
  }

  String campaignInProvince(String provinceName) {
    final random = Random();
    final outcome = random.nextDouble();

    // Get a list of opponent parties with mandates to lose
    final opponents =
        parties.where((p) => p != playerParty && p.mandates > 0).toList();
    if (opponents.isEmpty) {
      return 'Alla motståndare har 0 mandat! Ingen effekt.';
    }

    if (outcome < 0.1) {
      // 10% chance of great success
      playerParty.mandates += 2;
      final opponent1 = opponents[random.nextInt(opponents.length)];
      opponent1.mandates--;
      opponents.remove(
        opponent1,
      ); // Ensure we don't pick the same opponent twice
      final opponent2 =
          opponents.isNotEmpty
              ? opponents[random.nextInt(opponents.length)]
              : opponent1;
      opponent2.mandates--;
      return 'Fantastisk framgång i $provinceName! Ditt parti vinner 2 mandat, medan ${opponent1.abbreviation} och ${opponent2.abbreviation} tappar ett var.';
    } else if (outcome < 0.7) {
      // 60% chance of success
      playerParty.mandates++;
      final opponent = opponents[random.nextInt(opponents.length)];
      opponent.mandates--;
      return 'Lyckad kampanj i $provinceName! Ditt parti vinner ett mandat från ${opponent.abbreviation}.';
    } else if (outcome < 0.9) {
      // 20% chance of stalemate
      return 'Kampanjen i $provinceName möttes med likgiltighet. Ingen förändring i opinionen.';
    } else {
      // 10% chance of failure
      playerParty.mandates--;
      final opponent = opponents[random.nextInt(opponents.length)];
      opponent.mandates++;
      return 'Motgång i $provinceName! Ditt parti tappar ett mandat till ${opponent.abbreviation}.';
    }
  }
}
