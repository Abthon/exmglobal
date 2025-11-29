// GENERATED CODE - MANUAL HIVE ADAPTER
part of 'farmer_local_model.dart';

class FarmerLocalModelAdapter extends TypeAdapter<FarmerLocalModel> {
  @override
  final int typeId = 0;

  @override
  FarmerLocalModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FarmerLocalModel(
      id: fields[0] as String,
      serverId: fields[1] as String?,
      name: fields[2] as String,
      email: fields[3] as String,
      phone: fields[4] as String,
      username: fields[5] as String,
      image: fields[6] as String?,
      imageServerUrl: fields[7] as String?,
      syncStatus: fields[8] as int,
      lastSyncedAt: fields[9] as DateTime?,
      createdAt: fields[10] as DateTime,
      updatedAt: fields[11] as DateTime,
      syncErrorMessage: fields[12] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, FarmerLocalModel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.serverId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.phone)
      ..writeByte(5)
      ..write(obj.username)
      ..writeByte(6)
      ..write(obj.image)
      ..writeByte(7)
      ..write(obj.imageServerUrl)
      ..writeByte(8)
      ..write(obj.syncStatus)
      ..writeByte(9)
      ..write(obj.lastSyncedAt)
      ..writeByte(10)
      ..write(obj.createdAt)
      ..writeByte(11)
      ..write(obj.updatedAt)
      ..writeByte(12)
      ..write(obj.syncErrorMessage);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FarmerLocalModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
