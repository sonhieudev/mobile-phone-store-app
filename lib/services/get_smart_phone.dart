import 'package:pocketbase/pocketbase.dart';
import '../models/smart_phone.dart';
import '../services/pocketbase_service.dart';

class SmartphoneRepository {
  final PocketBase pb = PocketBaseService().pb;

  Future<List<Smart_phone>> fetchAll() async {
    try {
      final records = await pb.collection('smart_phones').getFullList();
      return records.map((r) => Smart_phone.fromRecord(r, pb)).toList();
    } catch (e) {
      print('fetchAll error: $e');
      return Smart_phone.samples;
    }
  }

  Future<List<Smart_phone>> fetchPage({int page = 1, int perPage = 20}) async {
    final pageResp = await pb
        .collection('smart_phones')
        .getList(page: page, perPage: perPage);
    return pageResp.items.map((r) => Smart_phone.fromRecord(r, pb)).toList();
  }
}
