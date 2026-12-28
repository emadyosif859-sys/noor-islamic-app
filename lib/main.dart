import 'package:material_ui/material_ui.dart';
import 'screens/home_shell.dart';
import 'services/audio_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.init();
  final audioService = AudioService();
  runApp(NoorApp(storage: storage, audioService: audioService));
}

class NoorApp extends StatefulWidget {
  const NoorApp({
    super.key,
    required this.storage,
    required this.audioService,
  });

  final StorageService storage;
  final AudioService audioService;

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
        isDarkMode: _isDarkMode,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
