import 'package:material_ui/material_ui.dart';

/// Warm, minimal palette. Monetary colours are semantic so the timeline can
/// tell incoming, outgoing and internal moves apart at a glance.
abstract final class AppTheme {
  static const _seed = Color(0xFFE07A5F); // terracotta

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      visualDensity: VisualDensity.standard,
      // Large, thumb-friendly targets by default.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
      ),
      extensions: [MoneyColors.of(brightness)],
    );
  }

  static final light = _build(Brightness.light);
  static final dark = _build(Brightness.dark);
}

class MoneyColors extends ThemeExtension<MoneyColors> {
  const MoneyColors({
    required this.incoming,
    required this.outgoing,
    required this.internal,
  });

  final Color incoming;
  final Color outgoing;
  final Color internal;

  factory MoneyColors.of(Brightness b) => b == Brightness.light
      ? const MoneyColors(
          incoming: Color(0xFF2E7D32),
          outgoing: Color(0xFFC62828),
          internal: Color(0xFF546E7A),
        )
      : const MoneyColors(
          incoming: Color(0xFF81C784),
          outgoing: Color(0xFFEF9A9A),
          internal: Color(0xFFB0BEC5),
        );

  @override
  MoneyColors copyWith({Color? incoming, Color? outgoing, Color? internal}) =>
      MoneyColors(
        incoming: incoming ?? this.incoming,
        outgoing: outgoing ?? this.outgoing,
        internal: internal ?? this.internal,
      );

  @override
  MoneyColors lerp(MoneyColors? other, double t) => other == null
      ? this
      : MoneyColors(
          incoming: Color.lerp(incoming, other.incoming, t)!,
          outgoing: Color.lerp(outgoing, other.outgoing, t)!,
          internal: Color.lerp(internal, other.internal, t)!,
        );
}
