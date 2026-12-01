import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Colores de la interfaz. Casi monocromo: la estructura la dan las líneas
/// finas; el color solo aparece en los datos (un acento) y en el error.
class Tokens {
  const Tokens({
    required this.bg,
    required this.subtle,
    required this.pressed,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.over,
  });

  final Color bg; // fondo de pantalla
  final Color subtle; // celdas vacías, campos
  final Color pressed; // estado pulsado de superficies
  final Color line; // divisores y bordes por defecto
  final Color lineStrong; // bordes de controles
  final Color ink; // texto e iconos principales
  final Color muted; // texto secundario (≥ 4,5:1)
  final Color accent; // hecho, progreso y datos
  final Color over; // te pasaste de un límite

  static const light = Tokens(
    bg: Color(0xFFFFFFFF),
    subtle: Color(0xFFF7F7F7),
    pressed: Color(0xFFF0F0F0),
    line: Color(0xFFEBEBEB),
    lineStrong: Color(0xFFD6D6D6),
    ink: Color(0xFF171717),
    muted: Color(0xFF666666),
    accent: Color(0xFF17785A),
    over: Color(0xFFCE2C31),
  );
  static const dark = Tokens(
    bg: Color(0xFF0A0A0A),
    subtle: Color(0xFF141414),
    pressed: Color(0xFF1C1C1C),
    line: Color(0xFF262626),
    lineStrong: Color(0xFF3A3A3A),
    ink: Color(0xFFEDEDED),
    muted: Color(0xFFA1A1A1),
    accent: Color(0xFF5CCB9D),
    over: Color(0xFFFF6369),
  );

  static Tokens of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

extension TokensX on BuildContext {
  Tokens get tokens => Tokens.of(this);
}

/// Radios: controles, superficies elevadas y hojas.
abstract final class Radii {
  static const double control = 6;
  static const double surface = 12;
  static const double sheet = 16;
  static const controlAll = BorderRadius.all(Radius.circular(control));
  static const surfaceAll = BorderRadius.all(Radius.circular(surface));
}

/// Escala de espaciado (múltiplos de 4).
abstract final class Space {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Margen horizontal de las pantallas.
  static const double page = 20;
}

/// El acento mezclado con el fondo; [intensity] de 0 a 1.
Color accentTint(BuildContext context, double intensity) => Color.alphaBlend(
  context.tokens.accent.withValues(alpha: intensity),
  context.tokens.bg,
);

const _darkInk = Color(0xFF171717);

/// Texto (blanco o tinta oscura) con mejor contraste sobre [bg].
Color readableOn(Color bg) {
  final l = bg.computeLuminance();
  final white = 1.05 / (l + .05);
  final dark = (l + .05) / (_darkInk.computeLuminance() + .05);
  return white >= dark ? Colors.white : _darkInk;
}

/// Duración de micro-interacciones; 0 si el usuario pidió reducir animaciones.
Duration motion(BuildContext context, [int ms = 150]) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: ms);

/// Curva ease-out fuerte para respuestas inmediatas.
const easeOut = Cubic(0.23, 1, 0.32, 1);

/// Estilo de cifras: tabulares, para que los números no "bailen".
const tabular = [FontFeature.tabularFigures()];

ThemeData buildTheme(Brightness brightness) {
  final t = brightness == Brightness.dark ? Tokens.dark : Tokens.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: t.ink,
    onPrimary: t.bg,
    secondary: t.accent,
    onSecondary: readableOn(t.accent),
    error: t.over,
    onError: Colors.white,
    surface: t.bg,
    onSurface: t.ink,
    outline: t.line,
  );
  final base = ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: 'Inter',
  );

  // Roles tipográficos (Inter 400/500/600; títulos en Inter Display).
  final text = base.textTheme
      .apply(bodyColor: t.ink, displayColor: t.ink)
      .copyWith(
        // Título de pantalla
        titleLarge: TextStyle(
          fontFamily: 'InterDisplay',
          fontSize: 30,
          height: 1.1,
          fontWeight: FontWeight.w600,
          letterSpacing: -1.0,
          color: t.ink,
        ),
        // Título de fila, sección y diálogo
        titleMedium: TextStyle(
          fontSize: 15,
          height: 1.3,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.15,
          color: t.ink,
        ),
        // Texto de lectura
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.45,
          fontWeight: FontWeight.w400,
          color: t.ink,
        ),
        // Texto secundario
        bodySmall: TextStyle(
          fontSize: 13,
          height: 1.35,
          fontWeight: FontWeight.w400,
          color: t.muted,
        ),
        // Etiquetas
        labelMedium: TextStyle(
          fontSize: 13,
          height: 1.2,
          fontWeight: FontWeight.w500,
          color: t.muted,
        ),
      );

  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: Radii.controlAll,
    borderSide: BorderSide(color: c, width: w),
  );

  return base.copyWith(
    scaffoldBackgroundColor: t.bg,
    textTheme: text,
    splashFactory: NoSplash.splashFactory,
    highlightColor: t.pressed,
    hoverColor: t.pressed,
    dividerTheme: DividerThemeData(color: t.line, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: t.bg,
      foregroundColor: t.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const Icon(LucideIcons.arrowLeft),
      closeButtonIconBuilder: (_) => const Icon(LucideIcons.x),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: t.bg,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      height: 64,
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? t.ink : t.muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 22,
          color: s.contains(WidgetState.selected) ? t.ink : t.muted,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: t.bg,
      indicatorColor: Colors.transparent,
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
      dragHandleColor: t.lineStrong,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Radii.sheet),
        ),
        side: BorderSide(color: t.line),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: t.bg,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: Radii.surfaceAll,
        side: BorderSide(color: t.line),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: t.bg,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: Radii.surfaceAll,
        side: BorderSide(color: t.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      border: border(t.lineStrong),
      enabledBorder: border(t.lineStrong),
      focusedBorder: border(t.ink, 1.5),
      errorBorder: border(t.over),
      focusedErrorBorder: border(t.over, 1.5),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: 14,
      ),
      helperStyle: TextStyle(fontSize: 13, color: t.muted),
      errorStyle: TextStyle(fontSize: 13, color: t.over),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: t.ink,
        foregroundColor: t.bg,
        disabledBackgroundColor: t.pressed,
        disabledForegroundColor: t.muted,
        minimumSize: const Size.fromHeight(48),
        shape: const RoundedRectangleBorder(borderRadius: Radii.controlAll),
        textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: t.ink,
        minimumSize: const Size(0, 48),
        side: BorderSide(color: t.lineStrong),
        shape: const RoundedRectangleBorder(borderRadius: Radii.controlAll),
        textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: t.ink,
        shape: const RoundedRectangleBorder(borderRadius: Radii.controlAll),
        textStyle: const TextStyle(fontWeight: FontWeight.w500),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: t.bg,
        foregroundColor: t.muted,
        selectedBackgroundColor: t.ink,
        selectedForegroundColor: t.bg,
        side: BorderSide(color: t.lineStrong),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        shape: const RoundedRectangleBorder(borderRadius: Radii.controlAll),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStatePropertyAll(t.bg),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? t.ink : t.lineStrong,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: t.ink,
      contentTextStyle: TextStyle(color: t.bg, fontSize: 14),
      actionTextColor: t.bg,
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(borderRadius: Radii.controlAll),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: t.ink,
      linearTrackColor: t.line,
    ),
  );
}
