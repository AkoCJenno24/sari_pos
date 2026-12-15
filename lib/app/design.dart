import 'package:material_ui/material_ui.dart';

import '../l10n/language.dart';

const teal = Color(0xff006354);
const mint = Color(0xffdaf4e7);
const gold = Color(0xffffda72);
const ink = Color(0xff103f37);
const error = Color(0xffa82817);
const corners = BorderRadius.all(Radius.circular(16));
const gap = SizedBox(height: 8, width: 8);
const strong = TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ink);
const amount = TextStyle(
  fontSize: 24,
  fontWeight: FontWeight.w800,
  color: ink,
  fontFeatures: [FontFeature.tabularFigures()],
);

final theme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: teal)
      .copyWith(primary: teal, onPrimary: Colors.white, error: error),
  scaffoldBackgroundColor: const Color(0xfff5faf7),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 52),
      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      shape: const RoundedRectangleBorder(borderRadius: corners),
    ),
  ),
);

class DemoPage extends StatelessWidget {
  const DemoPage({super.key, required this.child, this.back, this.drawer});
  final Widget child;
  final VoidCallback? back;
  final Widget? drawer;
  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return Scaffold(
      drawer: drawer,
      body: Builder(
        builder: (scaffoldContext) => SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (drawer != null)
                          IconButton(
                            key: const ValueKey('menu-button'),
                            onPressed: () =>
                                Scaffold.of(scaffoldContext).openDrawer(),
                            tooltip: t('Menu', 'Menu'),
                            icon: const Icon(Icons.menu, color: ink),
                          )
                        else if (back != null)
                          IconButton(
                            onPressed: back,
                            tooltip: t('Back', 'Bumalik'),
                            icon: const Icon(Icons.arrow_back),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: const BoxDecoration(
                            color: gold,
                            borderRadius: corners,
                          ),
                          child: const Text(
                            'SARI POS',
                            style: TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Expanded(child: child),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MoneyText extends StatelessWidget {
  const MoneyText(this.text, {super.key, this.style = amount});
  final String text;
  final TextStyle style;
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(text, style: style),
  );
}
