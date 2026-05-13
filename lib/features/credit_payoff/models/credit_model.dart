class CreditModel {
  final double principal;
  final double annualInterestRate;
  final int termInMonths;
  final DateTime startDate;

  CreditModel({
    this.principal = 0.0,
    this.annualInterestRate = 0.0,
    this.termInMonths = 0,
    DateTime? startDate,
  }) : startDate = startDate ?? DateTime.now();

  bool get isValid => principal > 0 && annualInterestRate > 0 && termInMonths > 0;

  CreditModel copyWith({
    double? principal,
    double? annualInterestRate,
    int? termInMonths,
    DateTime? startDate,
  }) {
    return CreditModel(
      principal: principal ?? this.principal,
      annualInterestRate: annualInterestRate ?? this.annualInterestRate,
      termInMonths: termInMonths ?? this.termInMonths,
      startDate: startDate ?? this.startDate,
    );
  }
}
