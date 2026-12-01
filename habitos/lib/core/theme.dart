import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Colores neutros de la interfaz (inspirados en Notion).
/// El color "de marca" vive solo en los datos: cada hábito tiene el suyo.
class Tokens {
  const Tokens({
    required this.bg,
    required this.subtle,
    required this.hairline,
    required this.ink,
    required this.muted,
  });

  final Color bg;
  final Color subtle; // fondos de celdas vacías y tarjetas
  final Color hairline; // líneas divisorias
  final Color ink; // texto principal
  final Color muted; // texto secundario

  static const light = Tokens(
    bg: Color(0xFFFFFFFF),
    subtle: Color(0xFFF7F6F3),
    hairline: Color(0xFFE9E9E7),
    ink: Color(0xFF37352F),
    muted: Color(0xFF6B6A65), // 5,4:1 sobre blanco
  );
  static const dark = Tokens(
    bg: Color(0xFF191919),
    subtle: Color(0xFF252525),
    hairline: Color(0xFF2F2F2F),
    ink: Color(0xFFEBEBEA),
    muted: Color(0xFF9B9A97),
  );

  static Tokens of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

extension TokensX on BuildContext {
  Tokens get tokens => Tokens.of(this);
}

/// Paleta de hábitos (colores de etiqueta de Notion).
const habitColors = <Color>[
  Color(0xFF448361), // verde
  Color(0xFF337EA9), // azul
  Color(0xFF9065B0), // morado
  Color(0xFFC14C8A), // rosa
  Color(0xFFD44C47), // rojo
  Color(0xFFD9730D), // naranja
  Color(0xFFCB912F), // amarillo
  Color(0xFF9F6B53), // café
  Color(0xFF787774), // gris
];

Color habitColor(int index) => habitColors[index % habitColors.length];

/// Mezcla [color] sobre el fondo con la [intensity] indicada (0–1).
Color tint(BuildContext context, Color color, double intensity) =>
    Color.alphaBlend(color.withValues(alpha: intensity), context.tokens.bg);

const _overColor = Color(0xFFD44C47);

const _darkInk = Color(0xFF1F1D1A);

/// Texto (blanco o tinta oscura) con mejor contraste sobre [bg].
Color readableOn(Color bg) {
  final l = bg.computeLuminance();
  final white = 1.05 / (l + .05);
  final dark = (l + .05) / (_darkInk.computeLuminance() + .05);
  return white >= dark ? Colors.white : _darkInk;
}

/// Versión del color del hábito apta para texto e iconos sobre su propio tinte
/// (los colores base son pastel y no llegan a 4,5:1 como texto).
Color habitInk(BuildContext context, Color color) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return Color.lerp(
    color,
    dark ? Colors.white : Colors.black,
    dark ? .35 : .38,
  )!;
}

/// Duración de micro-interacciones; 0 si el usuario pidió reducir animaciones.
Duration motion(BuildContext context, [int ms = 150]) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: ms);

/// Curva ease-out fuerte para respuestas inmediatas.
const easeOut = Cubic(0.23, 1, 0.32, 1);
Color get overColor => _overColor;

ThemeData buildTheme(Brightness brightness) {
  final t = brightness == Brightness.dark ? Tokens.dark : Tokens.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: t.ink,
    onPrimary: t.bg,
    secondary: t.ink,
    onSecondary: t.bg,
    error: _overColor,
    onError: Colors.white,
    surface: t.bg,
    onSurface: t.ink,
    outline: t.hairline,
  );
  final base = ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    useMaterial3: true,
  );
  final text = base.textTheme
      .apply(bodyColor: t.ink, displayColor: t.ink)
      .copyWith(
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          color: t.ink,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
          color: t.ink,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(
          fontSize: 14,
          color: t.ink,
        ),
        bodySmall: base.textTheme.bodySmall?.copyWith(
          fontSize: 12.5,
          color: t.muted,
        ),
        labelMedium: base.textTheme.labelMedium?.copyWith(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: t.muted,
        ),
      );
  return base.copyWith(
    scaffoldBackgroundColor: t.bg,
    textTheme: text,
    splashFactory: NoSplash.splashFactory,
    highlightColor: t.subtle,
    hoverColor: t.subtle,
    dividerTheme: DividerThemeData(color: t.hairline, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: t.bg,
      foregroundColor: t.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: t.bg,
      surfaceTintColor: Colors.transparent,
      indicatorColor: t.subtle,
      height: 64,
      elevation: 0,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: t.ink),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 22,
          color: s.contains(WidgetState.selected) ? t.ink : t.muted,
        ),
      ),
    ),
    // Botones de volver y cerrar de las barras superiores, también en Lucide.
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const Icon(LucideIcons.arrowLeft),
      closeButtonIconBuilder: (_) => const Icon(LucideIcons.x),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: t.bg,
      indicatorColor: t.subtle,
      useIndicator: true,
      minWidth: 88,
      selectedLabelTextStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: t.ink,
      ),
      unselectedLabelTextStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: t.muted,
      ),
      selectedIconTheme: IconThemeData(size: 22, color: t.ink),
      unselectedIconTheme: IconThemeData(size: 22, color: t.muted),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: t.bg,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: t.hairline,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: t.subtle,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: t.ink.withValues(alpha: .5)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: t.ink,
        foregroundColor: t.bg,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: t.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: t.bg,
        foregroundColor: t.muted,
        selectedBackgroundColor: t.subtle,
        selectedForegroundColor: t.ink,
        side: BorderSide(color: t.hairline),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStatePropertyAll(t.bg),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? t.ink : t.hairline,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: t.ink,
      contentTextStyle: TextStyle(color: t.bg),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );
}
