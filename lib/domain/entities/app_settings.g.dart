// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final int typeId = 3;

  @override
  AppSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettings(
      isAppEnabled: fields[0] as bool,
      isSpeedBasedEnabled: fields[1] as bool,
      isSmsBasedEnabled: fields[2] as bool,
      speedThresholdMbps: fields[3] as double,
      checkIntervalSeconds: fields[4] as int,
      cooldownSeconds: fields[5] as int,
      targetPhoneNumber: fields[6] as String,
      renewalMessage: fields[7] as String,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.isAppEnabled)
      ..writeByte(1)
      ..write(obj.isSpeedBasedEnabled)
      ..writeByte(2)
      ..write(obj.isSmsBasedEnabled)
      ..writeByte(3)
      ..write(obj.speedThresholdMbps)
      ..writeByte(4)
      ..write(obj.checkIntervalSeconds)
      ..writeByte(5)
      ..write(obj.cooldownSeconds)
      ..writeByte(6)
      ..write(obj.targetPhoneNumber)
      ..writeByte(7)
      ..write(obj.renewalMessage);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
