// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visit_customer.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class VisitCustomerAdapter extends TypeAdapter<VisitCustomer> {
  @override
  final int typeId = 6;

  @override
  VisitCustomer read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return VisitCustomer(
      id: fields[0] as int,
      name: fields[1] as String,
      address: fields[2] as String,
      number: fields[3] as String,
      mobileNumber: fields[4] as String,
      stand: fields[5] as bool,
      lat: fields[6] as String?,
      lng: fields[7] as String?,
      taxNo: fields[8] as String?,
      commercialNo: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, VisitCustomer obj) {
    writer
      ..writeByte(10)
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
      ..write(obj.taxNo)
      ..writeByte(9)
      ..write(obj.commercialNo);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisitCustomerAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
