import 'package:hive/hive.dart';
import '../models/flip_record.dart';

class FlipRepository {
  static const _boxName = 'flip_records';

  Box<FlipRecord> get _box => Hive.box<FlipRecord>(_boxName);

  List<FlipRecord> getAll() {
    final records = _box.values.toList();
    records.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return records;
  }

  Future<void> save(FlipRecord record) => _box.put(record.id, record);

  Future<void> delete(String id) => _box.delete(id);

  int get count => _box.length;
}
