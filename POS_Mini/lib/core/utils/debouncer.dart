import 'dart:async';

import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';

/// Delays an action until the user stops typing (e.g. product search),
/// so we don't call the API on every key press.
///
/// Remember to call [dispose] in your State's dispose().
class Debouncer {
  Debouncer({this.delay = AppConstants.searchDebounce});

  final Duration delay;
  Timer? _timer;

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void cancel() => _timer?.cancel();

  void dispose() => _timer?.cancel();
}
