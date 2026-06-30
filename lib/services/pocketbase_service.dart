import 'package:pocketbase/pocketbase.dart';

class PocketBaseService {
  static final PocketBaseService _instance = PocketBaseService._internal();
  factory PocketBaseService() => _instance;

  final PocketBase pb;

  PocketBaseService._internal() : pb = PocketBase('http://10.0.2.2:8090');
}
