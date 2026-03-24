// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reward_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RewardModelAdapter extends TypeAdapter<RewardModel> {
  @override
  final int typeId = 1;

  @override
  RewardModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RewardModel(
      id: fields[0] as String,
      title: fields[1] as String,
      titleEn: fields[2] as String,
      category: fields[3] as String,
      pointsPrice: fields[4] as int,
      milesPrice: fields[5] as int,
      description: fields[6] as String,
      imageUrl: fields[7] as String?,
      imageIconCode: fields[8] as int?,
      imageIcon: fields[9] as IconData?,
      cardNetworks: (fields[10] as List).cast<String>(),
      expiryDays: fields[11] as int,
      isFeatured: fields[12] as bool,
      stock: fields[13] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, RewardModel obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.titleEn)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.pointsPrice)
      ..writeByte(5)
      ..write(obj.milesPrice)
      ..writeByte(6)
      ..write(obj.description)
      ..writeByte(7)
      ..write(obj.imageUrl)
      ..writeByte(8)
      ..write(obj.imageIconCode)
      ..writeByte(9)
      ..write(obj.imageIcon)
      ..writeByte(10)
      ..write(obj.cardNetworks)
      ..writeByte(11)
      ..write(obj.expiryDays)
      ..writeByte(12)
      ..write(obj.isFeatured)
      ..writeByte(13)
      ..write(obj.stock);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RewardModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class RedeemedRewardAdapter extends TypeAdapter<RedeemedReward> {
  @override
  final int typeId = 2;

  @override
  RedeemedReward read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RedeemedReward(
      id: fields[0] as String,
      rewardId: fields[1] as String,
      title: fields[2] as String,
      titleEn: fields[3] as String,
      category: fields[4] as String,
      pointsUsed: fields[5] as int,
      redeemedAt: fields[6] as DateTime,
      expiresAt: fields[7] as DateTime?,
      voucherCode: fields[8] as String?,
      isUsed: fields[9] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, RedeemedReward obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.rewardId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.titleEn)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.pointsUsed)
      ..writeByte(6)
      ..write(obj.redeemedAt)
      ..writeByte(7)
      ..write(obj.expiresAt)
      ..writeByte(8)
      ..write(obj.voucherCode)
      ..writeByte(9)
      ..write(obj.isUsed);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RedeemedRewardAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
