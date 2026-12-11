import 'package:flutter/material.dart';
import 'data/schedule.dart';
import 'ui/diary_screen.dart';

void main() => runApp(const ZhurnalApp());

class ZhurnalApp extends StatelessWidget {
  const ZhurnalApp({super.key});

  ThemeData _theme(Brightness b) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB3261E), brightness: b),
        pageTransitionsTheme: const PageTransitionsTheme(builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        }),
      );

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Журнал пропусков',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: FutureBuilder<Schedule>(
          future: Schedule.load(),
          builder: (_, s) => s.hasData
              ? DiaryScreen(schedule: s.data!)
              : const Scaffold(body: Center(child: CircularProgressIndicator())),
        ),
      );
}
