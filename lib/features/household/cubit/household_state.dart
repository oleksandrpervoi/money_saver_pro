part of 'household_cubit.dart';

class HouseholdState extends Equatable {
  final HouseholdModel budget;

  const HouseholdState(this.budget);

  @override
  List<Object?> get props => [budget];
}
