import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/flip_record.dart';

class FlipDraftState extends Equatable {
  final FlipRecord? record;
  const FlipDraftState({this.record});
  @override
  List<Object?> get props => [record];
}

class FlipDraftCubit extends Cubit<FlipDraftState> {
  FlipDraftCubit() : super(const FlipDraftState());

  void setDraft(FlipRecord record) => emit(FlipDraftState(record: record));
  void clearDraft() => emit(const FlipDraftState());
}
