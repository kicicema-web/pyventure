// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PlayerAdapter extends TypeAdapter<Player> {
  @override
  final int typeId = 0;

  @override
  Player read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Player(
      name: fields[0] as String,
      xp: fields[1] as int,
      level: fields[2] as int,
      currentStreak: fields[3] as int,
      longestStreak: fields[4] as int,
      completedLessons: (fields[5] as List).cast<String>(),
      lastActiveDate: fields[6] as DateTime?,
      totalLinesWritten: fields[7] as int,
      totalTimeMinutes: fields[8] as int,
      avatarId: fields[9] as String,
      unlockedBadges: (fields[10] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, Player obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.xp)
      ..writeByte(2)
      ..write(obj.level)
      ..writeByte(3)
      ..write(obj.currentStreak)
      ..writeByte(4)
      ..write(obj.longestStreak)
      ..writeByte(5)
      ..write(obj.completedLessons)
      ..writeByte(6)
      ..write(obj.lastActiveDate)
      ..writeByte(7)
      ..write(obj.totalLinesWritten)
      ..writeByte(8)
      ..write(obj.totalTimeMinutes)
      ..writeByte(9)
      ..write(obj.avatarId)
      ..writeByte(10)
      ..write(obj.unlockedBadges);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayerAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
