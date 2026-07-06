import 'dart:io' show Directory, Platform;

import 'package:common/model/file_type.dart';
import 'package:flutter/foundation.dart';
import 'package:localsend_app/model/state/settings_state.dart';
import 'package:path_provider/path_provider.dart' as path;

Future<String> getDefaultDestinationDirectory() async {
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      final dir = await path.getDownloadsDirectory();
      return dir?.path ?? '/storage/emulated/0/Download';
    case TargetPlatform.iOS:
      return (await path.getApplicationDocumentsDirectory()).path;
    case TargetPlatform.linux:
    case TargetPlatform.macOS:
    case TargetPlatform.windows:
    case TargetPlatform.fuchsia:
      var downloadDir = await path.getDownloadsDirectory();
      if (downloadDir == null) {
        if (defaultTargetPlatform == TargetPlatform.windows) {
          downloadDir = Directory('${Platform.environment['HOMEPATH']}/Downloads');
          if (!downloadDir.existsSync()) {
            downloadDir = Directory(Platform.environment['HOMEPATH']!);
          }
        } else {
          downloadDir = Directory('${Platform.environment['HOME']}/Downloads');
          if (!downloadDir.existsSync()) {
            downloadDir = Directory(Platform.environment['HOME']!);
          }
        }
      }
      return downloadDir.path.replaceAll('\\', '/');
  }
}

Future<String> getCacheDirectory() async {
  return (await path.getTemporaryDirectory()).path;
}

Future<String> getDestionationDirectoryByFileType(FileType fileMimeType, SettingsState settings) async {
  final defaultDestination = await getDefaultDestinationDirectory();
  switch (fileMimeType) {
    case FileType.image:
      return settings.mediaDestination ?? defaultDestination;
    case FileType.video:
      return settings.mediaDestination ?? defaultDestination;
    case FileType.pdf:
      return settings.documentsDestination ?? defaultDestination;
    case FileType.other:
      return settings.destination ?? defaultDestination;
    default:
      return settings.destination ?? defaultDestination;
  }
}
