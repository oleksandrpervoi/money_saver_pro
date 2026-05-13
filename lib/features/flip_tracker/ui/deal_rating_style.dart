import 'package:flutter/material.dart';
import '../models/flip_model.dart';

extension DealRatingStyle on DealRating {
  String get label {
    switch (this) {
      case DealRating.losingMoney:
        return '💀 LOSING MONEY';
      case DealRating.breakEven:
        return '⚠️ BREAK EVEN';
      case DealRating.okayDeal:
        return '👌 OKAY DEAL';
      case DealRating.goodFlip:
        return '🔥 GOOD FLIP';
      case DealRating.amazingDeal:
        return '💎 AMAZING DEAL';
      case DealRating.jackpot:
        return '🚀 JACKPOT';
    }
  }

  Color get color {
    switch (this) {
      case DealRating.losingMoney:
        return Colors.redAccent;
      case DealRating.breakEven:
        return Colors.amber;
      case DealRating.okayDeal:
        return Colors.lightGreenAccent;
      case DealRating.goodFlip:
        return Colors.greenAccent;
      case DealRating.amazingDeal:
        return Colors.green;
      case DealRating.jackpot:
        return const Color(0xFFFFD700); // gold
    }
  }

  bool get isJackpot => this == DealRating.jackpot;
}
