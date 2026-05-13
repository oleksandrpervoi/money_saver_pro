import 'package:hive/hive.dart';
import 'flip_model.dart';

part 'flip_record.g.dart';

@HiveType(typeId: 0)
class FlipRecord extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final double purchasePrice;

  @HiveField(3)
  final double salePrice;

  @HiveField(4)
  final double expenses;

  @HiveField(5)
  final double taxRate;

  @HiveField(6)
  final double flatFee;

  @HiveField(7)
  final int categoryIndex; // FlipCategory.index — avoids storing enum directly

  @HiveField(8)
  final DateTime savedAt;

  @HiveField(9)
  final double netProfit;

  @HiveField(10)
  final double roi;

  FlipRecord({
    required this.id,
    required this.title,
    required this.purchasePrice,
    required this.salePrice,
    required this.expenses,
    required this.taxRate,
    required this.flatFee,
    required this.categoryIndex,
    required this.savedAt,
    required this.netProfit,
    required this.roi,
  });

  FlipCategory get category => FlipCategory.values[categoryIndex];

  factory FlipRecord.fromModel({
    required String id,
    required String title,
    required FlipModel model,
  }) {
    return FlipRecord(
      id: id,
      title: title,
      purchasePrice: model.purchasePrice,
      salePrice: model.salePrice,
      expenses: model.expenses,
      taxRate: model.taxRate,
      flatFee: model.flatFee,
      categoryIndex: model.category.index,
      savedAt: DateTime.now(),
      netProfit: model.netProfit,
      roi: model.roi,
    );
  }
}
