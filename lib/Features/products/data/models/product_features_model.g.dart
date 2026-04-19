// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_features_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProductFeatureAdapter extends TypeAdapter<ProductFeature> {
  @override
  final int typeId = 4;

  @override
  ProductFeature read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProductFeature(
      id: fields[0] as int,
      name: fields[1] as String,
      type: fields[2] as String,
      items: (fields[3] as List).cast<FeatureItem>(),
    );
  }

  @override
  void write(BinaryWriter writer, ProductFeature obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.items);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductFeatureAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
