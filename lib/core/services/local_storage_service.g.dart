// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_storage_service.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LocalUserAdapter extends TypeAdapter<LocalUser> {
  @override
  final int typeId = 0;

  @override
  LocalUser read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalUser()
      ..uid = fields[0] as String
      ..email = fields[1] as String
      ..displayName = fields[2] as String?
      ..photoURL = fields[3] as String?
      ..role = fields[4] as String
      ..isPremium = fields[5] as bool
      ..rawData = fields[6] as String?;
  }

  @override
  void write(BinaryWriter writer, LocalUser obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.uid)
      ..writeByte(1)
      ..write(obj.email)
      ..writeByte(2)
      ..write(obj.displayName)
      ..writeByte(3)
      ..write(obj.photoURL)
      ..writeByte(4)
      ..write(obj.role)
      ..writeByte(5)
      ..write(obj.isPremium)
      ..writeByte(6)
      ..write(obj.rawData);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalUserAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CachedCalculationAdapter extends TypeAdapter<CachedCalculation> {
  @override
  final int typeId = 1;

  @override
  CachedCalculation read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CachedCalculation()
      ..userId = fields[0] as String
      ..type = fields[1] as String
      ..createdAt = fields[2] as DateTime
      ..jsonData = fields[3] as String
      ..label = fields[4] as String?;
  }

  @override
  void write(BinaryWriter writer, CachedCalculation obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.userId)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.createdAt)
      ..writeByte(3)
      ..write(obj.jsonData)
      ..writeByte(4)
      ..write(obj.label);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CachedCalculationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
