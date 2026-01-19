import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_upgrade_version/flutter_upgrade_version.dart';



class InAppUpdateService {
  static Future<void> checkForUpdate() async {
    if (!Platform.isAndroid) return;

    try {
      InAppUpdateManager manager = InAppUpdateManager();
      AppUpdateInfo? appUpdateInfo = await manager.checkForUpdate();

      if (appUpdateInfo == null) return;

      if (appUpdateInfo.updateAvailability ==
          UpdateAvailability.developerTriggeredUpdateInProgress) {
        await manager.startAnUpdate(type: AppUpdateType.immediate);
      }

      else if (appUpdateInfo.updateAvailability ==
          UpdateAvailability.updateAvailable) {
        if (appUpdateInfo.immediateAllowed) {
          await manager.startAnUpdate(type: AppUpdateType.immediate);
        } else if (appUpdateInfo.flexibleAllowed) {
          await manager.startAnUpdate(type: AppUpdateType.flexible);
        }
      }
    } catch (e) {
      debugPrint("Update check failed: $e");
    }
  }
}
