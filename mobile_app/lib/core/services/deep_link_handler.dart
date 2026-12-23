import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Result of an Appwrite OAuth2 / password recovery deep link callback.
class DeepLinkEvent {
  final DeepLinkStatus status;

  /// Appwrite token/user id used by `createSession` or `updateRecovery`.
  final String? tokenId;

  /// Appwrite `secret` for the pending OAuth2 session or recovery token.
  final String? secret;

  /// Human readable error, present for [DeepLinkStatus.failure].
  final String? error;

  const DeepLinkEvent._(this.status, {this.tokenId, this.secret, this.error});

  const DeepLinkEvent.success(String tokenId, String secret)
      : this._(DeepLinkStatus.success, tokenId: tokenId, secret: secret);

  const DeepLinkEvent.recovery(String userId, String secret)
      : this._(DeepLinkStatus.recovery, tokenId: userId, secret: secret);

  const DeepLinkEvent.failure(String error)
      : this._(DeepLinkStatus.failure, error: error);
}

enum DeepLinkStatus { success, failure, recovery }

/// Bridges native deep links (`appwrite-callback-<projectId>://auth/...`)
/// back into Dart.
///
/// The Android side ([DeepLinkBridge] in Kotlin) forwards every callback URI
/// here and also exposes a pending URI so a cold start that launches straight
/// from the browser is not lost.
///
/// On desktop and web there is no native deep link bridge, so [init] is a
/// safe no-op there.
class DeepLinkHandler {
  DeepLinkHandler._();

  static final DeepLinkHandler instance = DeepLinkHandler._();

  static const String channelName = 'panorama/deep_link';

  static const String callbackScheme = 'appwrite-callback-6b29b8d20000318c7773';

  final StreamController<DeepLinkEvent> _controller =
      StreamController<DeepLinkEvent>.broadcast();

  Stream<DeepLinkEvent> get events => _controller.stream;

  MethodChannel? _channel;
  bool _initialized = false;
  String? _lastRaw;
  DateTime? _lastRawAt;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Registers the method channel handler and replays any pending deep link.
  /// Safe to call more than once; only the first call does anything.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    // The native bridge only exists in the Android runner.
    if (!_isAndroid) return;

    final channel = MethodChannel(channelName);
    _channel = channel;

    channel.setMethodCallHandler((call) async {
      if (call.method == 'onDeepLink') {
        final raw = call.arguments as String?;
        if (raw != null) _handle(raw);
        return true;
      }
      return false;
    });

    // Ask Kotlin for a URI that arrived before the Dart side was listening
    // (cold start: the browser launched the app directly).
    try {
      final pending = await channel.invokeMethod<String?>('getPendingDeepLink');
      if (pending != null && pending.isNotEmpty) {
        _handle(pending);
      }
    } on MissingPluginException {
      // Ignore: running on a platform without the native bridge.
    } catch (e) {
      debugPrint('DeepLinkHandler: init failed: $e');
    }
  }

  /// Parses a callback URI and emits a [DeepLinkEvent].
  void _handle(String raw) {
    // Native forwarding can deliver the same URI twice (cold start + intent);
    // ignore duplicates that arrive close together.
    final now = DateTime.now();
    if (_lastRaw == raw && _lastRawAt != null &&
        now.difference(_lastRawAt!) < const Duration(seconds: 5)) {
      return;
    }
    _lastRaw = raw;
    _lastRawAt = now;

    final uri = Uri.tryParse(raw);
    if (uri == null) return;

    // `scheme://auth/success`: `auth` is the URI host and `success` is the
    // first path segment. Also accept `scheme:///auth/success` shapes.
    final host = uri.host.toLowerCase();
    final segments = uri.pathSegments;
    String? action;
    if (host == 'auth' && segments.isNotEmpty) {
      action = segments.first.toLowerCase();
    } else if (segments.length >= 2 && segments[0].toLowerCase() == 'auth') {
      action = segments[1].toLowerCase();
    } else if (host == 'auth' && segments.isEmpty) {
      action = '';
    }
    final isSuccess = action == 'success';
    final isFailure = action == 'failure';
    final isRecovery = action == 'recovery';

    if (!isSuccess && !isFailure && !isRecovery) return;

    // Appwrite sends `userId` and/or `tokenId` plus `secret`.
    final userId = uri.queryParameters['userId'] ??
        uri.queryParameters['tokenId'];
    final secret = uri.queryParameters['secret'];

    if (isRecovery) {
      if (userId != null && userId.isNotEmpty && secret != null && secret.isNotEmpty) {
        _controller.add(DeepLinkEvent.recovery(userId, secret));
      } else {
        _controller.add(const DeepLinkEvent.failure(
            'The password reset link is invalid or expired.'));
      }
      return;
    }

    if (isSuccess && userId != null && userId.isNotEmpty && secret != null && secret.isNotEmpty) {
      _controller.add(DeepLinkEvent.success(userId, secret));
    } else {
      final error = uri.queryParameters['error'] ??
          uri.queryParameters['message'] ??
          'Sign-in was cancelled or failed. Please try again.';
      _controller.add(DeepLinkEvent.failure(error));
    }
  }

  Future<void> dispose() async {
    _initialized = false;
    try {
      await _channel?.invokeMethod('onDeepLinkDisposed');
    } catch (_) {
      // Channel not available on this platform.
    }
    await _controller.close();
  }
}
