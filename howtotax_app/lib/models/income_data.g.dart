// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income_data.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class IncomeDataAdapter extends TypeAdapter<IncomeData> {
  @override
  final int typeId = 0;

  @override
  IncomeData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return IncomeData(
      id: fields[0] as String,
      name: fields[1] as String,
      salary: fields[2] as double,
      freelance: fields[3] as double,
      merchant: fields[4] as double,
      otherIncome: fields[5] as double,
      personalAllowance: fields[6] as double,
      spouseAllowance: fields[7] as double,
      childAllowance: fields[8] as double,
      parentAllowance: fields[9] as double,
      insuranceAllowance: fields[10] as double,
      socialSecurityAllowance: fields[11] as double,
      housingLoanAllowance: fields[12] as double,
      donationAllowance: fields[13] as double,
      otherAllowance: fields[14] as double,
      createdAt: fields[15] as DateTime,
      updatedAt: fields[16] as DateTime,
      taxYear: fields[17] as int,
    );
  }

  @override
  void write(BinaryWriter writer, IncomeData obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.salary)
      ..writeByte(3)
      ..write(obj.freelance)
      ..writeByte(4)
      ..write(obj.merchant)
      ..writeByte(5)
      ..write(obj.otherIncome)
      ..writeByte(6)
      ..write(obj.personalAllowance)
      ..writeByte(7)
      ..write(obj.spouseAllowance)
      ..writeByte(8)
      ..write(obj.childAllowance)
      ..writeByte(9)
      ..write(obj.parentAllowance)
      ..writeByte(10)
      ..write(obj.insuranceAllowance)
      ..writeByte(11)
      ..write(obj.socialSecurityAllowance)
      ..writeByte(12)
      ..write(obj.housingLoanAllowance)
      ..writeByte(13)
      ..write(obj.donationAllowance)
      ..writeByte(14)
      ..write(obj.otherAllowance)
      ..writeByte(15)
      ..write(obj.createdAt)
      ..writeByte(16)
      ..write(obj.updatedAt)
      ..writeByte(17)
      ..write(obj.taxYear);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IncomeDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
