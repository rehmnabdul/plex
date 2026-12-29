import 'package:flutter/foundation.dart';

/// Prints [message] in debug mode, or in release when [printInRelease] is true.
void console(String message, {bool printInRelease = false}) {
  if (kDebugMode || printInRelease) {
    debugPrint("Console: \t\t\t\t$message");
  }
}

/// Runs [callBack] and returns its result.
T doWork<T>(T Function() callBack) => callBack();

/// Builds a widget by invoking [callBack].
T createWidget<T>(T Function() callBack) => callBack.call();

/// Runs [callBack] after [delayMillis] milliseconds.
dynamic delay(dynamic Function() callBack, {int delayMillis = 500}) async =>
    (await Future.delayed(Duration(milliseconds: delayMillis), callBack));

/// Schedules [callBack] on the event loop.
dynamic runAsync(dynamic Function() callBack) async =>
    (await Future(() => callBack.call()));
