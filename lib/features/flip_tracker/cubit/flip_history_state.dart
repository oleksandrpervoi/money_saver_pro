part of 'flip_history_cubit.dart';

abstract class FlipHistoryState extends Equatable {
  const FlipHistoryState();
  @override
  List<Object> get props => [];
}

class FlipHistoryLoaded extends FlipHistoryState {
  final List<FlipRecord> records;

  const FlipHistoryLoaded(this.records);

  @override
  List<Object> get props => [records];
}
