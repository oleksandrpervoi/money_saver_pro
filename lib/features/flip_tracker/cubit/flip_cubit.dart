import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/flip_model.dart';

part 'flip_state.dart';

class FlipCubit extends Cubit<FlipState> {
  FlipCubit() : super(FlipInitial());

  void calculate(FlipModel model) {
    if (model.isValid) {
      emit(FlipCalculated(
        model: model,
        grossProfit: model.grossProfit,
        taxPaid: model.taxAmount,
        netProfit: model.netProfit,
        roi: model.roi,
        margin: model.margin,
        breakEven: model.breakEvenPrice,
        dealRating: model.dealRating,
        category: model.category,
      ));
    } else {
      emit(FlipInitial());
    }
  }
}
