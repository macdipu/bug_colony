import 'package:bug_colony/app/app.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:bug_colony/features/progress/data/file_blob_store.dart';
import 'package:flame_3d/graphics.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Required on web (WebGPU backend); harmless elsewhere.
  await GpuBackend.initialize();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  // Web builds are for local checks only and keep progress in memory.
  final store = kIsWeb
      ? MemoryBlobStore()
      : FileBlobStore(await getApplicationSupportDirectory());
  runApp(App(store: store));
}
