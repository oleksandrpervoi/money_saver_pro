import 'package:flutter/material.dart';
import '../models/flip_model.dart';

extension DealRatingStyle on DealRating {
  String get label {
    switch (this) {
      case DealRating.losing:
        return 'LOSING';
      case DealRating.breakEven:
        return 'BREAK EVEN';
      case DealRating.marginal:
        return 'MARGINAL';
      case DealRating.profitable:
        return 'PROFITABLE';
      case DealRating.strongDeal:
        return 'STRONG DEAL';
      case DealRating.exceptional:
        return 'EXCEPTIONAL';
    }
  }

  Color get color {
    switch (this) {
      case DealRating.losing:
        return Colors.redAccent;
      case DealRating.breakEven:
        return Colors.blueGrey;
      case DealRating.marginal:
        return Colors.lightBlue;
      case DealRating.profitable:
        return Colors.lightGreen;
      case DealRating.strongDeal:
        return Colors.green;
      case DealRating.exceptional:
        return Colors.green.shade700;
    }
  }

  String get subtitle {
    switch (this) {
      case DealRating.losing:
        return "You're losing money on this deal";
      case DealRating.breakEven:
        return 'Barely profitable — consider negotiating';
      case DealRating.marginal:
        return 'Small profit — risky deal';
      case DealRating.profitable:
        return 'Solid profit margin';
      case DealRating.strongDeal:
        return 'Excellent profit on this flip';
      case DealRating.exceptional:
        return 'Outstanding return — great deal';
    }
  }
}
