import 'dart:typed_data';
import 'package:hive/hive.dart';

@HiveType(typeId: 3) // ✅ الرقم الجديد للهيكلة
class SubItem {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String packageName;
  @HiveField(3)
  final double cost;
  @HiveField(4)
  final String currency;
  @HiveField(5)
  final String cycle;
  @HiveField(6)
  final DateTime paymentDate; // (هنتعامل معاه كأنه Start Date)
  @HiveField(7)
  final bool isExternal;
  @HiveField(8)
  final Uint8List? icon;
  @HiveField(9)
  final String? note;
  @HiveField(10)
  final bool notifyForNote;
  @HiveField(11)
  final bool intentToCancel;
  @HiveField(12)
  final int preReminderDays;
  @HiveField(13)
  final String planType;
  @HiveField(14)
  final int reminderHour; // ✅ حفظ الساعة المخصصة للاشتراك
  @HiveField(15)
  final int reminderMinute; // ✅ حفظ الدقيقة المخصصة للاشتراك

  SubItem(
      {required this.id,
      required this.name,
      required this.packageName,
      required this.cost,
      required this.currency,
      required this.cycle,
      required this.paymentDate,
      required this.isExternal,
      this.icon,
      this.note,
      this.notifyForNote = false,
      this.intentToCancel = false,
      this.preReminderDays = 0,
      this.planType = 'Personal',
      required this.reminderHour,
      required this.reminderMinute});
}

class SubItemAdapter extends TypeAdapter<SubItem> {
  @override
  final int typeId = 3;

  @override
  SubItem read(BinaryReader reader) {
    return SubItem(
      id: reader.readString(),
      name: reader.readString(),
      packageName: reader.readString(),
      cost: reader.readDouble(),
      currency: reader.readString(),
      cycle: reader.readString(),
      paymentDate: DateTime.parse(reader.readString()),
      isExternal: reader.readBool(),
      icon: reader.readByteList(),
      note: (() {
        final n = reader.readString();
        return n.isEmpty ? null : n;
      })(),
      notifyForNote: reader.readBool(),
      intentToCancel: reader.readBool(),
      preReminderDays: reader.readInt(),
      planType: reader.readString(),
      reminderHour: reader.readInt(), // ✅ قراءة الساعة
      reminderMinute: reader.readInt(), // ✅ قراءة الدقيقة
    );
  }

  @override
  void write(BinaryWriter writer, SubItem obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.packageName);
    writer.writeDouble(obj.cost);
    writer.writeString(obj.currency);
    writer.writeString(obj.cycle);
    writer.writeString(obj.paymentDate.toIso8601String());
    writer.writeBool(obj.isExternal);
    writer.writeByteList(obj.icon ?? Uint8List(0));
    writer.writeString(obj.note ?? '');
    writer.writeBool(obj.notifyForNote);
    writer.writeBool(obj.intentToCancel);
    writer.writeInt(obj.preReminderDays);
    writer.writeString(obj.planType);
    writer.writeInt(obj.reminderHour); // ✅ حفظ الساعة
    writer.writeInt(obj.reminderMinute); // ✅ حفظ الدقيقة
  }
}
