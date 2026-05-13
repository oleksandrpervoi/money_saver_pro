part of 'credit_cubit.dart';

class PaymentSlot extends Equatable {
  final DateTime date;
  final double interest;
  final double principal;
  final double remainingBalance;

  const PaymentSlot({
    required this.date,
    required this.interest,
    required this.principal,
    required this.remainingBalance,
  });

  @override
  List<Object> get props => [date, interest, principal, remainingBalance];
}

abstract class CreditState extends Equatable {
  const CreditState();
  @override
  List<Object> get props => [];
}

class CreditInitial extends CreditState {}
class CreditLoading extends CreditState {}

class CreditCalculated extends CreditState {
  final double monthlyPayment;
  final double totalPayment;
  final double totalInterest;
  final List<PaymentSlot> schedule;

  const CreditCalculated({
    required this.monthlyPayment,
    required this.totalPayment,
    required this.totalInterest,
    required this.schedule,
  });

  @override
  List<Object> get props => [monthlyPayment, totalPayment, totalInterest, schedule];
}

class CreditError extends CreditState {
  final String message;
  const CreditError(this.message);
  @override
  List<Object> get props => [message];
}
