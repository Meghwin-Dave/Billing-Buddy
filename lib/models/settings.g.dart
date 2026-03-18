// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SettingsAdapter extends TypeAdapter<Settings> {
  @override
  final int typeId = 0;

  @override
  Settings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Settings(
      companyName: fields[0] as String,
      companyTagline: fields[1] as String,
      companyGstin: fields[2] as String,
      companyContact: fields[3] as String,
      addressLine1: fields[4] as String,
      addressLine2: fields[5] as String,
      cityPin: fields[6] as String,
      bankName: fields[7] as String,
      bankBranch: fields[8] as String,
      accountNumber: fields[9] as String,
      ifsc: fields[10] as String,
      authorisedSignatory: fields[11] as String,
      enabledColumns: (fields[12] as List).cast<String>(),
      columnWidths: (fields[13] as Map).cast<String, double>(),
    );
  }

  @override
  void write(BinaryWriter writer, Settings obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.companyName)
      ..writeByte(1)
      ..write(obj.companyTagline)
      ..writeByte(2)
      ..write(obj.companyGstin)
      ..writeByte(3)
      ..write(obj.companyContact)
      ..writeByte(4)
      ..write(obj.addressLine1)
      ..writeByte(5)
      ..write(obj.addressLine2)
      ..writeByte(6)
      ..write(obj.cityPin)
      ..writeByte(7)
      ..write(obj.bankName)
      ..writeByte(8)
      ..write(obj.bankBranch)
      ..writeByte(9)
      ..write(obj.accountNumber)
      ..writeByte(10)
      ..write(obj.ifsc)
      ..writeByte(11)
      ..write(obj.authorisedSignatory)
      ..writeByte(12)
      ..write(obj.enabledColumns)
      ..writeByte(13)
      ..write(obj.columnWidths);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
