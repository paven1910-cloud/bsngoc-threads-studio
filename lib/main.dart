import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'data/services/gemini_service.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/notification_service.dart';
import 'ui/app_shell.dart';
import 'ui/core/app_theme.dart';
import 'ui/view_models/studio_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  await NotificationService.instance.initialize();

  final viewModel = StudioViewModel(
    storage: LocalStorageService(),
    gemini: GeminiService(),
  );
  await viewModel.init();

  runApp(BSNgocThreadsStudioApp(viewModel: viewModel));
}

class BSNgocThreadsStudioApp extends StatelessWidget {
  const BSNgocThreadsStudioApp({super.key, required this.viewModel});

  final StudioViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BS. Ngọc Threads Studio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: AppShell(viewModel: viewModel),
    );
  }
}
