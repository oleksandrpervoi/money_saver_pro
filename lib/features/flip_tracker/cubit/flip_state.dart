part of 'flip_cubit.dart';

abstract class FlipState extends Equatable {
  const FlipState();
  @override
  List<Object> get props => [];
}

class FlipInitial extends FlipState {}

class FlipCalculated extends FlipState {
  final FlipModel model;
  final double grossProfit;
  final double taxPaid;
  final double netProfit;
  final double roi;
  final double margin;
  final double breakEven;
  final DealRating dealRating;
  final FlipCategory category;

  const FlipCalculated({
    required this.model,
    required this.grossProfit,
    required this.taxPaid,
    required this.netProfit,
    required this.roi,
    required this.margin,
    required this.breakEven,
    required this.dealRating,
    required this.category,
  });

  @override
  List<Object> get props =>
      [model, grossProfit, taxPaid, netProfit, roi, margin, breakEven, dealRating, category];
}
