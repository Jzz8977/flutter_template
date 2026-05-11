import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'rootNavigator');

final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>(debugLabel: 'rootScaffoldMessenger');

BuildContext? get rootContext => rootNavigatorKey.currentContext;

NavigatorState? get rootNavigator => rootNavigatorKey.currentState;

ScaffoldMessengerState? get rootMessenger =>
    rootScaffoldMessengerKey.currentState;
