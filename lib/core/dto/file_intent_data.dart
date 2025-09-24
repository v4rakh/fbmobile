import 'package:flutter_sharing_intent/model/sharing_file.dart';

class SharingIntentData {
  final List<SharedFile> files;

  SharingIntentData({required this.files});

  SharingIntentData.initial() : files = [];
}
