// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sent_order_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SentOrderResponseAdapter extends TypeAdapter<SentOrderResponse> {
  @override
  final int typeId = 10;

  @override
  SentOrderResponse read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SentOrderResponse(
      data: (fields[0] as List).cast<SentOrderModel>(),
      total: fields[1] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SentOrderResponse obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.data)
      ..writeByte(1)
      ..write(obj.total);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SentOrderResponseAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SentOrderModelAdapter extends TypeAdapter<SentOrderModel> {
  @override
  final int typeId = 11;

  @override
  SentOrderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SentOrderModel(
      id: fields[0] as int,
      start: fields[1] as String,
      note: fields[2] as String?,
      price: fields[3] as num,
      date: fields[4] as String,
      products: (fields[5] as List).cast<SentProductModel>(),
      customer: fields[6] as SentCustomerModel,
    );
  }

  @override
  void write(BinaryWriter writer, SentOrderModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.start)
      ..writeByte(2)
      ..write(obj.note)
      ..writeByte(3)
      ..write(obj.price)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.products)
      ..writeByte(6)
      ..write(obj.customer);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SentOrderModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SentProductModelAdapter extends TypeAdapter<SentProductModel> {
  @override
  final int typeId = 12;

  @override
  SentProductModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SentProductModel(
      id: fields[0] as int,
      nameAr: fields[1] as String,
      price: fields[2] as num,
      priceF: fields[3] as num,
      priceType: fields[4] as String,
      image: fields[5] as String,
      pivot: fields[6] as SentPivotModel,
    );
  }

  @override
  void write(BinaryWriter writer, SentProductModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nameAr)
      ..writeByte(2)
      ..write(obj.price)
      ..writeByte(3)
      ..write(obj.priceF)
      ..writeByte(4)
      ..write(obj.priceType)
      ..writeByte(5)
      ..write(obj.image)
      ..writeByte(6)
      ..write(obj.pivot);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SentProductModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SentPivotModelAdapter extends TypeAdapter<SentPivotModel> {
  @override
  final int typeId = 13;

  @override
  SentPivotModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SentPivotModel(
      quantity: fields[0] as int,
      detail: fields[1] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SentPivotModel obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.quantity)
      ..writeByte(1)
      ..write(obj.detail);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SentPivotModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SentCustomerModelAdapter extends TypeAdapter<SentCustomerModel> {
  @override
  final int typeId = 14;

  @override
  SentCustomerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SentCustomerModel(
      id: fields[0] as int,
      name: fields[1] as String,
      address: fields[2] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, SentCustomerModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.address);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SentCustomerModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
