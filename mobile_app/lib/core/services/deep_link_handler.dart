import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Result of a Google OAuth2 (Appwrite token flow) deep link callback.
class DeepLinkEvent {
  final DeepLinkStatus status;

  /// Appwrite `tokenId` (the user id used by `createSession`).
  final String? tokenId;

  /// Appwrite `secret` for the pending OAuth2 session.
  final String? secret;

  /// Human readable error, present for [DeepLinkStatus.failure].
  final String? error;

  const DeepLinkEvent._(this.status, {this.tokenId, this.secret, this.error});

  const DeepLinkEvent.success(String tokenId, String secret)
      : this._(DeepLinkStatus.success, tokenId: tokenId, secret: secret);

  const DeepLinkEvent.failure(String error)
      : this._(DeepLinkStatus.failure, error: error);
}

enum DeepLinkStatus { success, failure }

/// Bridges native deep links (`appwrite-callback-<projectId>://auth/success`)
/// back into Dart.
///
/// The Android side ([DeepLinkBridge] in Kotlin) forwards every callback URI
/// here and also exposes a pending URI so a cold start that launches straight
/// from the browser is not lost.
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

  /// Registers the method channel handler and replays any pending deep link.
  /// Safe to call more than once; only the first call does anything.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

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
    final pending = await channel.invokeMethod<String?>('getPendingDeepLink');
    if (pending != null && pending.isNotEmpty) {
      _handle(pending);
    }
  }

  /// Parses a callback URI and emits a [DeepLinkEvent].
  void _handle(String raw) {
    final uri = Uri.tryParse(raw);
    if (uri == null) return;

    final segments = uri.pathSegments;
    final isSuccess = segments.length >= 2 && segments[0] == 'auth' && segments[1] == 'success';
    final isFailure = segments.length >= 2 && segments[0] == 'auth' && segments[1] == 'failure';

    if (!isSuccess && !isFailure) return;

    final tokenId = uri.queryParameters['tokenId'];
    final secret = uri.queryParameters['secret'];

    if (isSuccess && tokenId != null && tokenId.isNotEmpty && secret != null) {
      _controller.add(DeepLinkEvent.success(tokenId, secret));
    } else {
      final error = uri.queryParameters['error'] ??
          uri.queryParameters['message'] ??
          'Sign-in was cancelled or failed. Please try again.';
      _controller.add(DeepLinkEvent.failure(error));
    }
  }

  Future<void> dispose() async {
    _initialized = false;
    await _channel?.invokeMethod('onDeepLinkDisposed');
    await _controller.close();
  }
}