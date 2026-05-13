// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flip_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FlipRecordAdapter extends TypeAdapter<FlipRecord> {
  @override
  final int typeId = 0;

  @override
  FlipRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FlipRecord(
      id: fields[0] as String,
      title: fields[1] as String,
      purchasePrice: fields[2] as double,
      salePrice: fields[3] as double,
      expenses: fields[4] as double,
      taxRate: fields[5] as double,
      flatFee: fields[6] as double,
      categoryIndex: fields[7] as int,
      savedAt: fields[8] as DateTime,
      netProfit: fields[9] as double,
      roi: fields[10] as double,
    );
  }

  @override
  void write(BinaryWriter writer, FlipRecord obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.purchasePrice)
      ..writeByte(3)
      ..write(obj.salePrice)
      ..writeByte(4)
      ..write(obj.expenses)
      ..writeByte(5)
      ..write(obj.taxRate)
      ..writeByte(6)
      ..write(obj.flatFee)
      ..writeByte(7)
      ..write(obj.categoryIndex)
      ..writeByte(8)
      ..write(obj.savedAt)
      ..writeByte(9)
      ..write(obj.netProfit)
      ..writeByte(10)
      ..write(obj.roi);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlipRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
