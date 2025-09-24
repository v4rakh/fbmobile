import 'dart:async';

import 'package:logger/logger.dart';

import '../enums/event.dart';
import '../util/logger.dart';

class EventService {
  final Logger _logger = getLogger();
  final StreamController<Event> _controller =
      StreamController<Event>.broadcast();

  StreamController<Event> get controller => _controller;

  void addEvent(Event event) {
    if (_controller.hasListener) {
      _logger.d("[$runtimeType] addEvent: $event");
      _controller.add(event);
    } else {
      _logger.d("[$runtimeType] addEvent: no listeners");
    }
  }
}
