import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../logic/payoff_calculator.dart';

part 'credit_state.dart';

class CreditCubit extends Cubit<CreditState> {
  CreditCubit() : super(CreditInitial());

  // Mode 2: user knows the term, calculate monthly payment
  void calculateByTerm({
    required double principal,
    required double annualRate,
    required int termMonths,
    required DateTime startDate,
  }) {
    if (principal <= 0 || annualRate < 0 || termMonths <= 0) {
      emit(const CreditError('Fill in all fields correctly'));
      return;
    }
    emit(CreditLoading());

    final monthly = PayoffCalculator.calculateMonthlyPayment(principal, annualRate, termMonths);
    final total = monthly * termMonths;
    final interest = total - principal;
    final payoffDate = PayoffCalculator.calculateEndDate(startDate, termMonths);

    emit(CreditCalculated(
      mode: LoanCalcMode.byTerm,
      monthlyPayment: monthly,
      totalPayment: total,
      totalInterest: interest,
      payoffMonths: termMonths,
      payoffDate: payoffDate,
    ));
  }

  // Mode 1: user knows monthly payment, calculate payoff time
  void calculateByPayment({
    required double principal,
    required double annualRate,
    required double monthlyPayment,
    required DateTime startDate,
  }) {
    if (principal <= 0 || annualRate < 0 || monthlyPayment <= 0) {
      emit(const CreditError('Fill in all fields correctly'));
      return;
    }
    final minPayment = principal * (annualRate / 100 / 12);
    if (monthlyPayment <= minPayment) {
      emit(const CreditError(
          'Monthly payment is too low — it does not cover the interest'));
      return;
    }
    emit(CreditLoading());

    final months = PayoffCalculator.calculatePayoffMonths(principal, annualRate, monthlyPayment);
    final total = monthlyPayment * months;
    final interest = total - principal;
    final payoffDate = PayoffCalculator.calculateEndDate(startDate, months);

    emit(CreditCalculated(
      mode: LoanCalcMode.byPayment,
      monthlyPayment: monthlyPayment,
      totalPayment: total,
      totalInterest: interest,
      payoffMonths: months,
      payoffDate: payoffDate,
    ));
  }
}
