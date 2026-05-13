import 'package:equatable/equatable.dart';

class CustomExpense extends Equatable {
  final String id;
  final String name;
  final double amount;

  const CustomExpense({
    required this.id,
    required this.name,
    required this.amount,
  });

  CustomExpense copyWith({String? id, String? name, double? amount}) =>
      CustomExpense(
        id: id ?? this.id,
        name: name ?? this.name,
        amount: amount ?? this.amount,
      );

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'amount': amount};

  factory CustomExpense.fromMap(Map<dynamic, dynamic> map) => CustomExpense(
        id: map['id'] as String,
        name: map['name'] as String,
        amount: (map['amount'] as num).toDouble(),
      );

  @override
  List<Object?> get props => [id, name, amount];
}
