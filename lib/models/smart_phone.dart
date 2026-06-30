
import 'package:pocketbase/pocketbase.dart';

class Smart_phone {
  String company;
  String name;
  String price;
  String image_Url; 
  List<String> imageList; 

  Smart_phone(
    this.company,
    this.name,
    this.price,
    this.image_Url, [
    this.imageList = const [],
  ]);

 
  factory Smart_phone.fromRecord(RecordModel record, PocketBase pb) {
    print(
      'DEBUG - Raw Record Data: ${record.data}',
    ); 

    final thumbnailFile = record.getStringValue('thumnail') ?? '';

    final rawImages = (record.getListValue('images') ?? []).cast<String>();

 

    final thumbnailUrl = thumbnailFile.isNotEmpty
        ? '${pb.baseUrl}/api/files/${record.collectionId}/${record.id}/$thumbnailFile'
        : '';


    final images = rawImages
        .map((f) => pb.getFileUrl(record, f).toString())
        .toList();
    print('DEBUG - Image URLs: $images'); //

    return Smart_phone(
      record.getStringValue('brand') ?? '',
      record.getStringValue('name') ?? '',
      record.getStringValue('price') ?? '',
      thumbnailUrl,
      images,
    );
  }


  static List<Smart_phone> samples = [
    Smart_phone(
      'Apple',
      'Iphone 17',
      '24.990.000đ',
      'assets/iphone-17-xanh1.jpg',
      [
        'assets/iphone-17-xanh1.jpg',
        'assets/iphone-17-xanh1-2.jpg',
        'assets/iphone-17-xanh1-3.jpg',
      ],
    ),
  ];
}
