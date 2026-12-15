import 'package:material_ui/material_ui.dart';
import 'package:scoreflow/features/home/home_page.dart';
import 'package:scoreflow/ui/theme/app_theme.dart';

class ScoreFlowApp extends StatelessWidget {
  const ScoreFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '谱流 ScoreFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const HomePage(),
    );
  }
}
