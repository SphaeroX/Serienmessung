import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen on while the MCP server runs: a locked screen sends the
/// app to the background, which stops the server.
abstract class ScreenAwake {
  Future<void> set(bool on);
}

class WakelockScreenAwake implements ScreenAwake {
  @override
  Future<void> set(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } catch (_) {
      // Without the plugin (tests, unsupported platform) the screen may
      // turn off; the server then stops with the app.
    }
  }
}
