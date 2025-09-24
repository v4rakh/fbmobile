import 'dart:async';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:fbmobile/core/dto/file_intent_data.dart';
import 'package:fbmobile/ui/views/about_view.dart';
import 'package:fbmobile/ui/views/home_view.dart';
import 'package:fbmobile/ui/views/login_view.dart';
import 'package:fbmobile/ui/views/profile_view.dart';
import 'package:fbmobile/ui/views/tabbar_container_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sharing_intent/flutter_sharing_intent.dart';
import 'package:flutter_sharing_intent/model/sharing_file.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';

import 'core/enums/event.dart';
import 'core/manager/dialog_manager.dart';
import 'core/manager/lifecycle_manager.dart';
import 'core/models/session.dart';
import 'core/services/dialog_service.dart';
import 'core/services/event_service.dart';
import 'core/services/navigation_service.dart';
import 'core/services/session_service.dart';
import 'core/services/sharing_intent_service.dart';
import 'core/util/logger.dart';
import 'locator.dart';
import 'ui/shared/app_colors.dart';
import 'ui/views/startup_view.dart';

class MyApp extends StatefulWidget {
  MyApp({super.key}) {
    initializeDateFormatting('en');
  }

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  static final _defaultLightColorScheme = ColorScheme.fromSwatch(
    primarySwatch: myColor,
    brightness: Brightness.light,
  );
  static final _defaultDarkColorScheme = ColorScheme.fromSwatch(
    primarySwatch: myColor,
    brightness: Brightness.dark,
  );

  final Logger _logger = getLogger();
  final SharingIntentService _sharingIntentService =
      locator<SharingIntentService>();
  final NavigationService _navigationService = locator<NavigationService>();
  final EventService _eventService = locator<EventService>();

  late StreamSubscription _sharingIntentSub;
  late StreamSubscription _eventSub;

  List<SharedFile> _sharedFiles = [];

  @override
  void initState() {
    super.initState();

    // For watching events
    // - upload modal is mounted: send temporarily stored received intent files
    // - upload modal processed intent files: clear temporarily stored intent files
    _eventSub = _eventService.controller.stream.listen((event) {
      _logger.d("[$runtimeType] Received event '$event'");

      if (Event.uploadModalProcessedIntentFiles == event) {
        _logger.d("[$runtimeType] Clearing sharing intent files");
        _sharedFiles.clear();
        return;
      }

      if (Event.uploadModalMounted == event && _sharedFiles.isNotEmpty) {
        _logger.d(
          '[$runtimeType] Upload widget is mounted and there are sharing intent files to process',
        );

        List<SharedFile> files = _sharedFiles;
        _sharingIntentService.addData(SharingIntentData(files: files));
        return;
      }
    }, onError: _errorEventSub);

    // For sharing images coming from outside the app while the app is in the memory
    _sharingIntentSub = FlutterSharingIntent.instance.getMediaStream().listen(
      (List<SharedFile> value) {
        _logger.d("[$runtimeType] Retrieved '${value.length}' sharing intent files");
        _processSharingIntent(value);
      },
      onError: (err) {
        _errorSharingIntentSub(err);
      },
    );

    // For sharing images coming from outside the app while the app is closed
    FlutterSharingIntent.instance.getInitialSharing().then((
      List<SharedFile> value,
    ) {
      _logger.d(
        "[$runtimeType] Retrieved '${value.length}' sharing intent files while being inactive before",
      );
      _processSharingIntent(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    var localizationDelegate = LocalizedApp.of(context).delegate;

    return LocalizationProvider(
      state: LocalizationProvider.of(context).state,
      child: StreamProvider<SharingIntentData?>(
        initialData: SharingIntentData.initial(),
        create: (context) => locator<SharingIntentService>().controller.stream,
        child: StreamProvider<Event?>(
          initialData: null,
          create: (context) => locator<EventService>().controller.stream,
          child: StreamProvider<Session?>(
            initialData: Session.initial(),
            create: (context) =>
                locator<SessionService>().sessionController.stream,
            child: LifeCycleManager(
              child: DynamicColorBuilder(
                builder: (lightColorScheme, darkColorScheme) {
                  return MaterialApp(
                    debugShowCheckedModeBanner: false,
                    title: translate('app.title'),
                    builder: (context, child) => Navigator(
                      key: locator<DialogService>().dialogNavigationKey,
                      onGenerateRoute: (settings) => MaterialPageRoute(
                        builder: (context) => DialogManager(child: child),
                      ),
                    ),
                    theme: ThemeData(
                      useMaterial3: true,
                      brightness: Brightness.light,
                      colorScheme: lightColorScheme ?? _defaultLightColorScheme,
                    ),
                    darkTheme: ThemeData(
                      useMaterial3: true,
                      colorScheme: darkColorScheme ?? _defaultDarkColorScheme,
                    ),
                    initialRoute: StartUpView.routeName,
                    routes: {
                      AboutView.routeName: (context) => AboutView(),
                      StartUpView.routeName: (context) => StartUpView(),
                      HomeView.routeName: (context) => TabBarContainerView(
                        navigationTabKey:
                            locator<NavigationService>().navigationTabKey,
                        uploadModalKey: _navigationService.uploadModalKey,
                      ),
                      LoginView.routeName: (context) => LoginView(),
                      ProfileView.routeName: (context) => ProfileView(),
                    },
                    navigatorKey: locator<NavigationService>().navigationKey,
                    supportedLocales: localizationDelegate.supportedLocales,
                    locale: localizationDelegate.currentLocale,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _eventSub.cancel();
    _sharingIntentSub.cancel();
    super.dispose();
  }

  void _processSharingIntent(List<SharedFile> files) async {
    if (files.isNotEmpty) {
      if (_navigationService.isUploadModalMounted()) {
        _sharingIntentService.addData(SharingIntentData(files: files));
        return;
      }

      _logger.d("[$runtimeType] Upload widget is unmounted, waiting...");
      _sharedFiles = files;
      _navigationService.moveToTabUpload();
    }
  }

  void _errorSharingIntentSub(dynamic err) {
    _logger.e('[$runtimeType] Error during retrieval of sharing intent files: $err');
  }

  void _errorEventSub(dynamic err) {
    _logger.e('[$runtimeType] Error during event subscription: $err');
  }
}
