import 'dart:js_interop';

import 'package:web/web.dart' as web;

bool get browserFullscreenActive => web.document.fullscreenElement != null;

Future<bool> enterBrowserFullscreen() async {
  try {
    if (browserFullscreenActive) return true;

    final root = web.document.documentElement;

    if (root == null) return false;

    await root.requestFullscreen().toDart;

    return browserFullscreenActive;
  } catch (_) {
    return false;
  }
}

Future<bool> exitBrowserFullscreen() async {
  try {
    if (browserFullscreenActive) {
      await web.document.exitFullscreen().toDart;
    }

    return !browserFullscreenActive;
  } catch (_) {
    return false;
  }
}
