import 'package:flutter/material.dart';
import 'config/app_constants.dart';
import 'config/app_meta.dart';
import 'config/app_theme.dart';
import 'data/homeo_repository.dart';
import 'state/homeo_controller.dart';
import 'ui/platform_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HomeoCareProApp());
}

class HomeoCareProApp extends StatefulWidget {
  const HomeoCareProApp({super.key});

  @override
  State<HomeoCareProApp> createState() => _HomeoCareProAppState();
}

class _HomeoCareProAppState extends State<HomeoCareProApp> {
  late final HomeoController _controller;

  @override
  void initState() {
    super.initState();
    _controller = HomeoController(repository: HomeoRepository());
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final appTitle = _controller.settings.appName.isNotEmpty
            ? _controller.settings.appName
            : AppMeta.appName;

        return MaterialApp(
          title: appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.desktopTheme(),
          darkTheme: AppTheme.desktopDarkTheme(),
          themeMode: switch (_controller.themeMode) {
            AppThemeMode.day => ThemeMode.light,
            AppThemeMode.night => ThemeMode.dark,
            AppThemeMode.auto => ThemeMode.system,
          },
          home: _controller.isLoading
              ? const _SplashView()
              : PlatformShellRouter(controller: _controller),
        );
      },
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.tealPrimary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.local_hospital_rounded, color: Colors.white, size: 56),
            SizedBox(height: 14),
            Text(
              AppMeta.appName,
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 4),
            Text(
              'v${AppMeta.version}',
              style: TextStyle(color: Color(0xFFA5D8E6), fontSize: 13),
            ),
            SizedBox(height: 20),
            CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
          ],
        ),
      ),
    );
  }
}
