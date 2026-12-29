import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'shell.dart';
import 'theme.dart';

class PointOfSaleApp extends StatelessWidget {
  const PointOfSaleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeModeNotifier,
        builder: (context, themeMode, _) {
          return MaterialApp(
            title: 'Punto Fresco',
            debugShowCheckedModeBanner: false,
            themeMode: themeMode,
            theme: buildAppTheme(brightness: Brightness.light),
            darkTheme: buildAppTheme(brightness: Brightness.dark),
            builder: (context, child) {
              final isDark = switch (themeMode) {
                ThemeMode.dark => true,
                ThemeMode.light => false,
                ThemeMode.system =>
                  MediaQuery.platformBrightnessOf(context) == Brightness.dark,
              };

              return Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? const [
                                Color(0xFF101816),
                                Color(0xFF17231F),
                                Color(0xFF111923),
                              ]
                            : const [
                                Color(0xFFF7FBFA),
                                Color(0xFFEAF5F2),
                                Color(0xFFF2F6FB),
                              ],
                        stops: const [0, 0.55, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    top: -150,
                    right: -120,
                    child: _AmbientGlow(
                      color: isDark
                          ? const Color(0x252EC9A5)
                          : const Color(0x332EC9A5),
                      size: 390,
                    ),
                  ),
                  Positioned(
                    bottom: -180,
                    left: -150,
                    child: _AmbientGlow(
                      color: isDark
                          ? const Color(0x194A9BCA)
                          : const Color(0x224A9BCA),
                      size: 440,
                    ),
                  ),
                  // ignore: use_null_aware_elements
                  if (child != null) child,
                ],
              );
            },
            home: const AppShell(),
          );
        },
      ),
    );
  }
}

class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      ),
    );
  }
}
