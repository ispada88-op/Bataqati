// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'credit_card_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CreditCardModelAdapter extends TypeAdapter<CreditCardModel> {
  @override
  final int typeId = 0;

  @override
  CreditCardModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CreditCardModel(
      id: fields[0] as String,
      bankName: fields[1] as String,
      cardName: fields[2] as String,
      cardLast4: fields[3] as String,
      cardType: fields[4] as String,
      cardColorValue: fields[5] as int,
      creditLimit: fields[6] as double,
      currentBalance: fields[7] as double,
      statementBalance: fields[8] as double,
      minimumPayment: fields[9] as double,
      dueDate: fields[10] as DateTime,
      interestRate: fields[11] as double,
      cashBackRate: fields[12] as double,
      rewardRate: fields[13] as double,
      network: fields[14] as String,
      isPremium: fields[15] as bool,
      cardLogo: fields[16] as String?,
      loyaltyPoints: fields[17] as int,
    );
  }

  @override
  void write(BinaryWriter writer, CreditCardModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.bankName)
      ..writeByte(2)
      ..write(obj.cardName)
      ..writeByte(3)
      ..write(obj.cardLast4)
      ..writeByte(4)
      ..write(obj.cardType)
      ..writeByte(5)
      ..write(obj.cardColorValue)
      ..writeByte(6)
      ..write(obj.creditLimit)
      ..writeByte(7)
      ..write(obj.currentBalance)
      ..writeByte(8)
      ..write(obj.statementBalance)
      ..writeByte(9)
      ..write(obj.minimumPayment)
      ..writeByte(10)
      ..write(obj.dueDate)
      ..writeByte(11)
      ..write(obj.interestRate)
      ..writeByte(12)
      ..write(obj.cashBackRate)
      ..writeByte(13)
      ..write(obj.rewardRate)
      ..writeByte(14)
      ..write(obj.network)
      ..writeByte(15)
      ..write(obj.isPremium)
      ..writeByte(16)
      ..write(obj.cardLogo)
      ..writeByte(17)
      ..write(obj.loyaltyPoints);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreditCardModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
