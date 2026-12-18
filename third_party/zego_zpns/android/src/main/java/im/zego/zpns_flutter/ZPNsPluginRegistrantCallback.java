package im.zego.zpns_flutter;

import io.flutter.embedding.engine.FlutterEngine;

/**
 * Registers the host application's Flutter plugins into the background {@link FlutterEngine}
 * that ZPNs creates for its background message isolate.
 *
 * <p>Implement this in a custom {@link android.app.Application} subclass, calling {@code
 * GeneratedPluginRegistrant.registerWith(flutterEngine)} in {@link #registerWith}, then pass the
 * implementation to {@link ZegoZpnsPlugin#setPluginRegistrant} from {@code onCreate()}. Without
 * this, the background isolate has no plugins registered, so any MethodChannel call from your
 * background message handler to another plugin (including your own) fails silently.
 */
public interface ZPNsPluginRegistrantCallback {
  void registerWith(FlutterEngine flutterEngine);
}
