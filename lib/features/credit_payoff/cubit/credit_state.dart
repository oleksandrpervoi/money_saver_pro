part of 'credit_cubit.dart';

enum LoanCalcMode { byPayment, byTerm }

abstract class CreditState extends Equatable {
  const CreditState();
  @override
  List<Object> get props => [];
}

class CreditInitial extends CreditState {}
class CreditLoading extends CreditState {}

class CreditCalculated extends CreditState {
  final LoanCalcMode mode;
  final double monthlyPayment;
  final double totalPayment;
  final double totalInterest;
  final int payoffMonths;
  final DateTime payoffDate;

  const CreditCalculated({
    required this.mode,
    required this.monthlyPayment,
    required this.totalPayment,
    required this.totalInterest,
    required this.payoffMonths,
    required this.payoffDate,
  });

  @override
  List<Object> get props =>
      [mode, monthlyPayment, totalPayment, totalInterest, payoffMonths, payoffDate];
}

class CreditError extends CreditState {
  final String message;
  const CreditError(this.message);
  @override
  List<Object> get props => [message];
}
