import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:superwallkit_flutter/superwallkit_flutter.dart';

/// True when Superwall finished configuring on this device.
bool ready = false;

/// Configures Superwall at startup with this platform's public key.
void configureSuperwall() {
  if (kIsWeb) return;
  final platform = defaultTargetPlatform;
  if (platform != TargetPlatform.iOS && platform != TargetPlatform.android) {
    return;
  }

  final key = platform == TargetPlatform.iOS
      ? const String.fromEnvironment('SUPERWALL_IOS_API_KEY')
      : const String.fromEnvironment('SUPERWALL_ANDROID_API_KEY');
  if (key.isEmpty || !key.startsWith('pk_')) return;

  try {
    Superwall.configure(key, completion: () async {
      try {
        ready = await Superwall.shared.getConfigurationStatus() ==
            ConfigurationStatus.configured;
      } catch (_) {}
    });
  } catch (_) {}
}

/// Records the completed project save as one Superwall event.
Future<void> recordProjectSavedEvent() async {
  if (!ready) return;
  try {
    final result =
        await Superwall.shared.getPresentationResult('app_metric_project_saved');
    if (result is PlacementNotFoundPresentationResult) {
      await Superwall.shared.registerPlacement('app_metric_project_saved');
    }
  } catch (_) {}
}
