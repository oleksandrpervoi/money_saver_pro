import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/credit_model.dart';

part 'credit_state.dart';

class CreditCubit extends Cubit<CreditState> {
  CreditCubit() : super(CreditInitial());

  void calculate(CreditModel model) {
    if (!model.isValid) {
      emit(const CreditError('Fill in all debt details correctly'));
      return;
    }

    emit(CreditLoading());

    final monthlyRate = model.annualInterestRate / 100 / 12;
    final factor = pow(1 + monthlyRate, model.termInMonths).toDouble();
    final monthlyPayment = model.principal * monthlyRate * factor / (factor - 1);
    
    final totalPayment = monthlyPayment * model.termInMonths;
    final totalInterest = totalPayment - model.principal;

    List<PaymentSlot> schedule = [];
    double currentBalance = model.principal;

    for (int i = 0; i < model.termInMonths; i++) {
      double interestForMonth = currentBalance * monthlyRate;
      double principalForMonth = monthlyPayment - interestForMonth;
      currentBalance -= principalForMonth;

      // Calculate future month dates
      DateTime paymentDate = DateTime(
        model.startDate.year, 
        model.startDate.month + i, 
        model.startDate.day
      );

      schedule.add(PaymentSlot(
        date: paymentDate,
        interest: interestForMonth,
        principal: principalForMonth,
        remainingBalance: currentBalance < 0 ? 0 : currentBalance,
      ));
    }

    emit(CreditCalculated(
      monthlyPayment: monthlyPayment,
      totalPayment: totalPayment,
      totalInterest: totalInterest,
      schedule: schedule,
    ));
  }
}
