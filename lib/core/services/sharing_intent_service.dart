import 'dart:async';

import 'package:fbmobile/core/dto/file_intent_data.dart';
import 'package:logger/logger.dart';

import '../util/logger.dart';

class SharingIntentService {
  final Logger _logger = getLogger();
  final StreamController<SharingIntentData> _controller = StreamController<SharingIntentData>.broadcast();

  StreamController<SharingIntentData> get controller => _controller;

  void addData(SharingIntentData data) {
    if (controller.hasListener) {
      _logger.d("[$runtimeType] addData");
      controller.add(data);
    } else {
      _logger.d("[$runtimeType] addData: no listeners");
    }
  }
}
