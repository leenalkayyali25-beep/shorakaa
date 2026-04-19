// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filter_company_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CompanyVisitAdapter extends TypeAdapter<CompanyVisit> {
  @override
  final int typeId = 20;

  @override
  CompanyVisit read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CompanyVisit(
      id: fields[0] as int,
      name: fields[1] as String,
      address: fields[2] as String,
      number: fields[3] as String,
      mobileNumber: fields[4] as String,
      stand: fields[5] as bool,
      lat: fields[6] as String?,
      lng: fields[7] as String?,
      day: fields[11] as int,
      sort: fields[12] as int,
      visited: fields[8] as bool,
      bought: fields[9] as bool,
      actionTaken: fields[10] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, CompanyVisit obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.address)
      ..writeByte(3)
      ..write(obj.number)
      ..writeByte(4)
      ..write(obj.mobileNumber)
      ..writeByte(5)
      ..write(obj.stand)
      ..writeByte(6)
      ..write(obj.lat)
      ..writeByte(7)
      ..write(obj.lng)
      ..writeByte(8)
      ..write(obj.visited)
      ..writeByte(9)
      ..write(obj.bought)
      ..writeByte(10)
      ..write(obj.actionTaken)
      ..writeByte(11)
      ..write(obj.day)
      ..writeByte(12)
      ..write(obj.sort);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompanyVisitAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
