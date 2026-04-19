// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feature_item_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FeatureItemAdapter extends TypeAdapter<FeatureItem> {
  @override
  final int typeId = 5;

  @override
  FeatureItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FeatureItem(
      id: fields[0] as int,
      name: fields[1] as String,
    );
  }

  @override
  void write(BinaryWriter writer, FeatureItem obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeatureItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
