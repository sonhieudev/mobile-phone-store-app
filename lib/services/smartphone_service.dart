import 'package:pocketbase/pocketbase.dart';
import '../models/smart_phone.dart';

class SmartPhoneService {
  final PocketBase pb;
  static const String collectionName = 'smart_phones';

  SmartPhoneService(this.pb);

  Future<List<Smart_phone>> getAllSmartphones() async {
    try {
      final records = await pb.collection(collectionName).getFullList();
      print('DEBUG - Number of records: ${records.length}');
      print('DEBUG - First record: ${records.first.toJson()}');
      return records
          .map((record) => Smart_phone.fromRecord(record, pb))
          .toList();
    } catch (e) {
      print('Lỗi khi lấy danh sách smartphone: $e');

      return Smart_phone.samples;
    }
  }


  Future<Smart_phone?> getSmartphoneById(String id) async {
    try {
      final record = await pb.collection(collectionName).getOne(id);
      return Smart_phone.fromRecord(record, pb);
    } catch (e) {
      print('Lỗi khi lấy smartphone theo ID: $e');
      return null;
    }
  }

  
  Future<List<Smart_phone>> searchSmartphones(String query) async {
    try {
      final records = await pb
          .collection(collectionName)
          .getFullList(filter: 'name ~ "$query" || brand ~ "$query"');
      return records
          .map((record) => Smart_phone.fromRecord(record, pb))
          .toList();
    } catch (e) {
      print('Lỗi khi tìm kiếm smartphones: $e');
      return [];
    }
  }
}
