import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../../ui/views/navbar_authenticated.dart';
import '../util/logger.dart';

class NavigationService {
  final GlobalKey<NavigatorState> _navigationKey = GlobalKey<NavigatorState>();
  final GlobalKey<AuthenticatedNavBarState> _navigationTabKey = GlobalKey<AuthenticatedNavBarState>();
  final GlobalKey _uploadModalKey = GlobalKey();

  GlobalKey<NavigatorState> get navigationKey => _navigationKey;
  GlobalKey<AuthenticatedNavBarState> get navigationTabKey => _navigationTabKey;
  GlobalKey get uploadModalKey => _uploadModalKey;

  final Logger logger = getLogger();

  void pop() {
    logger.d('[$runtimeType] pop');
    _navigationKey.currentState!.pop();
  }

  Future<dynamic> navigateTo(String routeName, {dynamic arguments}) {
    logger.d('[$runtimeType] navigateTo $routeName');
    return _navigationKey.currentState!
        .pushNamed(routeName, arguments: arguments);
  }

  Future<dynamic> navigateAndReplaceTo(String routeName, {dynamic arguments}) {
    logger.d('[$runtimeType] navigateAndReplaceTo $routeName');
    return _navigationKey.currentState!
        .pushReplacementNamed(routeName, arguments: arguments);
  }

  bool isUploadModalMounted() {
    return _uploadModalKey.currentContext != null;
  }

  void moveToTabUpload() {
    logger.d('[$runtimeType] moveToTabUpload');
    _navigationTabKey.currentState?.updateIndex(0);
  }

  void moveToTabHistory() {
    logger.d('[$runtimeType] moveToTabHistory');
    _navigationTabKey.currentState?.updateIndex(1);
  }

  void moveToTabProfile() {
    logger.d('[$runtimeType] moveToTabProfile');
    _navigationTabKey.currentState?.updateIndex(2);
  }
}
