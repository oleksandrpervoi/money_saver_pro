import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/flip_record.dart';
import '../repositories/flip_repository.dart';

part 'flip_history_state.dart';

class FlipHistoryCubit extends Cubit<FlipHistoryState> {
  final FlipRepository _repo;

  FlipHistoryCubit(this._repo) : super(const FlipHistoryLoaded([])) {
    load();
  }

  void load() {
    emit(FlipHistoryLoaded(_repo.getAll()));
  }

  Future<void> save(FlipRecord record) async {
    await _repo.save(record);
    load();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    load();
  }

  int get count => _repo.count;
}
