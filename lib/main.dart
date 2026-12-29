import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'screens/home_shell.dart';
import 'services/ad_service.dart';
import 'services/audio_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.init();
  final audioService = AudioService();
  final adService = AdService();
  unawaited(adService.initialize());
  runApp(
    NoorApp(
      storage: storage,
      audioService: audioService,
      adService: adService,
    ),
  );
}

class NoorApp extends StatefulWidget {
  const NoorApp({
    super.key,
    required this.storage,
    required this.audioService,
    required this.adService,
  });

  final StorageService storage;
  final AudioService audioService;
  final AdService adService;

  @override
  State<NoorApp> createState() => _NoorAppState();
}

class _NoorAppState extends State<NoorApp> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.storage.isDarkMode;
  }

  @override
  void dispose() {
    widget.audioService.dispose();
    widget.adService.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    setState(() => _isDarkMode = !_isDarkMode);
    widget.storage.setDarkMode(_isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'نور — القرآن والأذكار والأذان',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: HomeShell(
        storage: widget.storage,
        audioService: widget.audioService,
        adService: widget.adService,
        isDarkMode: _isDarkMode,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
