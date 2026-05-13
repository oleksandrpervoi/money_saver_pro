import 'package:equatable/equatable.dart';
import 'custom_expense.dart';

class HouseholdModel extends Equatable {
  // Housing
  final double rent;
  final double mortgage;
  final double propertyTax;
  final double homeInsurance;
  // Utilities
  final double electricity;
  final double gas;
  final double water;
  final double internet;
  final double phone;
  // Transportation
  final double carPayment;
  final double carInsurance;
  final double fuel;
  final double publicTransit;
  // Food
  final double groceries;
  final double diningOut;
  // Custom
  final List<CustomExpense> customExpenses;

  const HouseholdModel({
    this.rent = 0,
    this.mortgage = 0,
    this.propertyTax = 0,
    this.homeInsurance = 0,
    this.electricity = 0,
    this.gas = 0,
    this.water = 0,
    this.internet = 0,
    this.phone = 0,
    this.carPayment = 0,
    this.carInsurance = 0,
    this.fuel = 0,
    this.publicTransit = 0,
    this.groceries = 0,
    this.diningOut = 0,
    this.customExpenses = const [],
  });

  double get monthlyTotal =>
      rent +
      mortgage +
      propertyTax +
      homeInsurance +
      electricity +
      gas +
      water +
      internet +
      phone +
      carPayment +
      carInsurance +
      fuel +
      publicTransit +
      groceries +
      diningOut +
      customExpenses.fold(0.0, (sum, e) => sum + e.amount);

  double get annualTotal => monthlyTotal * 12;

  HouseholdModel copyWith({
    double? rent,
    double? mortgage,
    double? propertyTax,
    double? homeInsurance,
    double? electricity,
    double? gas,
    double? water,
    double? internet,
    double? phone,
    double? carPayment,
    double? carInsurance,
    double? fuel,
    double? publicTransit,
    double? groceries,
    double? diningOut,
    List<CustomExpense>? customExpenses,
  }) =>
      HouseholdModel(
        rent: rent ?? this.rent,
        mortgage: mortgage ?? this.mortgage,
        propertyTax: propertyTax ?? this.propertyTax,
        homeInsurance: homeInsurance ?? this.homeInsurance,
        electricity: electricity ?? this.electricity,
        gas: gas ?? this.gas,
        water: water ?? this.water,
        internet: internet ?? this.internet,
        phone: phone ?? this.phone,
        carPayment: carPayment ?? this.carPayment,
        carInsurance: carInsurance ?? this.carInsurance,
        fuel: fuel ?? this.fuel,
        publicTransit: publicTransit ?? this.publicTransit,
        groceries: groceries ?? this.groceries,
        diningOut: diningOut ?? this.diningOut,
        customExpenses: customExpenses ?? this.customExpenses,
      );

  Map<String, dynamic> toMap() => {
        'rent': rent,
        'mortgage': mortgage,
        'propertyTax': propertyTax,
        'homeInsurance': homeInsurance,
        'electricity': electricity,
        'gas': gas,
        'water': water,
        'internet': internet,
        'phone': phone,
        'carPayment': carPayment,
        'carInsurance': carInsurance,
        'fuel': fuel,
        'publicTransit': publicTransit,
        'groceries': groceries,
        'diningOut': diningOut,
        'customExpenses':
            customExpenses.map((e) => e.toMap()).toList(),
      };

  factory HouseholdModel.fromMap(Map<dynamic, dynamic> map) => HouseholdModel(
        rent: (map['rent'] as num?)?.toDouble() ?? 0,
        mortgage: (map['mortgage'] as num?)?.toDouble() ?? 0,
        propertyTax: (map['propertyTax'] as num?)?.toDouble() ?? 0,
        homeInsurance: (map['homeInsurance'] as num?)?.toDouble() ?? 0,
        electricity: (map['electricity'] as num?)?.toDouble() ?? 0,
        gas: (map['gas'] as num?)?.toDouble() ?? 0,
        water: (map['water'] as num?)?.toDouble() ?? 0,
        internet: (map['internet'] as num?)?.toDouble() ?? 0,
        phone: (map['phone'] as num?)?.toDouble() ?? 0,
        carPayment: (map['carPayment'] as num?)?.toDouble() ?? 0,
        carInsurance: (map['carInsurance'] as num?)?.toDouble() ?? 0,
        fuel: (map['fuel'] as num?)?.toDouble() ?? 0,
        publicTransit: (map['publicTransit'] as num?)?.toDouble() ?? 0,
        groceries: (map['groceries'] as num?)?.toDouble() ?? 0,
        diningOut: (map['diningOut'] as num?)?.toDouble() ?? 0,
        customExpenses: (map['customExpenses'] as List<dynamic>?)
                ?.map((e) => CustomExpense.fromMap(e as Map))
                .toList() ??
            [],
      );

  @override
  List<Object?> get props => [
        rent, mortgage, propertyTax, homeInsurance,
        electricity, gas, water, internet, phone,
        carPayment, carInsurance, fuel, publicTransit,
        groceries, diningOut, customExpenses,
      ];
}
