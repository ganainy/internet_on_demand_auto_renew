// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'renewal_event.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RenewalEventAdapter extends TypeAdapter<RenewalEvent> {
  @override
  final int typeId = 2;

  @override
  RenewalEvent read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RenewalEvent(
      id: fields[0] as String,
      timestamp: fields[1] as DateTime,
      trigger: fields[2] as RenewalTrigger,
      outcome: fields[3] as EventOutcome,
      message: fields[4] as String?,
      speedMbps: fields[5] as double?,
      thresholdMbps: fields[6] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, RenewalEvent obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.trigger)
      ..writeByte(3)
      ..write(obj.outcome)
      ..writeByte(4)
      ..write(obj.message)
      ..writeByte(5)
      ..write(obj.speedMbps)
      ..writeByte(6)
      ..write(obj.thresholdMbps);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RenewalEventAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class RenewalTriggerAdapter extends TypeAdapter<RenewalTrigger> {
  @override
  final int typeId = 0;

  @override
  RenewalTrigger read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return RenewalTrigger.speedBased;
      case 1:
        return RenewalTrigger.smsBased;
      case 2:
        return RenewalTrigger.manual;
      default:
        return RenewalTrigger.speedBased;
    }
  }

  @override
  void write(BinaryWriter writer, RenewalTrigger obj) {
    switch (obj) {
      case RenewalTrigger.speedBased:
        writer.writeByte(0);
        break;
      case RenewalTrigger.smsBased:
        writer.writeByte(1);
        break;
      case RenewalTrigger.manual:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RenewalTriggerAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class EventOutcomeAdapter extends TypeAdapter<EventOutcome> {
  @override
  final int typeId = 1;

  @override
  EventOutcome read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return EventOutcome.success;
      case 1:
        return EventOutcome.rateLimited;
      case 2:
        return EventOutcome.permissionDenied;
      case 3:
        return EventOutcome.error;
      case 4:
        return EventOutcome.info;
      default:
        return EventOutcome.success;
    }
  }

  @override
  void write(BinaryWriter writer, EventOutcome obj) {
    switch (obj) {
      case EventOutcome.success:
        writer.writeByte(0);
        break;
      case EventOutcome.rateLimited:
        writer.writeByte(1);
        break;
      case EventOutcome.permissionDenied:
        writer.writeByte(2);
        break;
      case EventOutcome.error:
        writer.writeByte(3);
        break;
      case EventOutcome.info:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventOutcomeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
