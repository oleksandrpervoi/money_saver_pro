import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/household_model.dart';
import '../repositories/household_repository.dart';

part 'household_state.dart';

class HouseholdCubit extends Cubit<HouseholdState> {
  final HouseholdRepository _repo;
  Timer? _debounce;

  HouseholdCubit(this._repo) : super(HouseholdState(_repo.load()));

  void update(HouseholdModel budget) {
    emit(HouseholdState(budget));
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      _repo.save(budget);
    });
  }

  @override
  Future<void> close() async {
    _debounce?.cancel();
    await _repo.save(state.budget);
    return super.close();
  }
}
