import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Colores de la interfaz. Monocromo: tinta sobre lienzo gris con tarjetas
/// blancas. El único color es el anillo de "hoy" y el rojo de "te pasaste".
class Tokens {
  const Tokens({
    required this.bg,
    required this.card,
    required this.subtle,
    required this.pressed,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.onInk,
    required this.muted,
    required this.dotEmpty,
    required this.today,
    required this.over,
  });

  final Color bg; // lienzo de pantalla
  final Color card; // tarjetas y hojas
  final Color subtle; // campos y fondos suaves sobre una tarjeta
  final Color pressed; // estado pulsado
  final Color line; // divisores
  final Color lineStrong; // bordes de controles
  final Color ink; // texto, iconos y datos "hechos"
  final Color onInk; // texto sobre fondos de tinta
  final Color muted; // texto secundario (≥ 4,5:1)
  final Color dotEmpty; // punto de un día sin registro
  final Color today; // anillo del día de hoy
  final Color over; // te pasaste de un límite

  /// Los datos usan la tinta: ya no hay un color de acento propio.
  Color get accent => ink;

  static const light = Tokens(
    bg: Color(0xFFF2F2F2),
    card: Color(0xFFFFFFFF),
    subtle: Color(0xFFF5F5F5),
    pressed: Color(0xFFECECEC),
    line: Color(0xFFE8E8E8),
    lineStrong: Color(0xFFCFCFCF),
    ink: Color(0xFF111111),
    onInk: Color(0xFFFFFFFF),
    muted: Color(0xFF6B6B6B),
    dotEmpty: Color(0xFFDCDCDC),
    today: Color(0xFFE5A100),
    over: Color(0xFFD93636),
  );
  static const dark = Tokens(
    bg: Color(0xFF0A0A0A),
    card: Color(0xFF161616),
    subtle: Color(0xFF1D1D1D),
    pressed: Color(0xFF242424),
    line: Color(0xFF262626),
    lineStrong: Color(0xFF3C3C3C),
    ink: Color(0xFFF2F2F2),
    onInk: Color(0xFF0A0A0A),
    muted: Color(0xFF9B9B9B),
    dotEmpty: Color(0xFF2E2E2E),
    today: Color(0xFFFFC53D),
    over: Color(0xFFFF6B6B),
  );

  static Tokens of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

extension TokensX on BuildContext {
  Tokens get tokens => Tokens.of(this);
}

/// Radios: píldoras y círculos para controles, 12 para fichas y campos,
/// 24 para tarjetas y 28 para hojas y diálogos.
abstract final class Radii {
  static const double control = 999;
  static const double tile = 12;
  static const double card = 24;
  static const double sheet = 28;
  static const controlAll = BorderRadius.all(Radius.circular(control));
  static const tileAll = BorderRadius.all(Radius.circular(tile));
  static const cardAll = BorderRadius.all(Radius.circular(card));
  // Alias de uso en menús y diálogos pequeños.
  static const double surface = 16;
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

/// La tinta mezclada con la tarjeta; [intensity] de 0 a 1.
Color accentTint(BuildContext context, double intensity) => Color.alphaBlend(
  context.tokens.ink.withValues(alpha: intensity),
  context.tokens.card,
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
    onPrimary: t.onInk,
    secondary: t.ink,
    onSecondary: t.onInk,
    error: t.over,
    onError: Colors.white,
    surface: t.card,
    onSurface: t.ink,
    outline: t.line,
  );
  final base = ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: 'Inter',
  );

  // Roles tipográficos (Inter 400/500/600; títulos y cifras en Inter Display).
  final text = base.textTheme
      .apply(bodyColor: t.ink, displayColor: t.ink)
      .copyWith(
        // Título de pantalla
        titleLarge: TextStyle(
          fontFamily: 'InterDisplay',
          fontSize: 32,
          height: 1.1,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.1,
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
    borderRadius: Radii.tileAll,
    borderSide: BorderSide(color: c, width: w),
  );
  const pill = StadiumBorder();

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
    // La barra inferior es propia (floating_nav.dart); el riel solo se usa en pantallas anchas.
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: t.bg,
      indicatorColor: t.card,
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
      backgroundColor: t.card,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: t.lineStrong,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: t.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.sheet),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: t.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: Radii.surfaceAll),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: t.subtle,
      border: border(Colors.transparent),
      enabledBorder: border(Colors.transparent),
      focusedBorder: border(t.ink, 1.5),
      errorBorder: border(t.over),
      focusedErrorBorder: border(t.over, 1.5),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Space.lg,
        vertical: 14,
      ),
      helperStyle: TextStyle(fontSize: 13, color: t.muted),
      errorStyle: TextStyle(fontSize: 13, color: t.over),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: t.ink,
        foregroundColor: t.onInk,
        disabledBackgroundColor: t.pressed,
        disabledForegroundColor: t.muted,
        minimumSize: const Size.fromHeight(52),
        shape: pill,
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: t.ink,
        backgroundColor: t.pressed,
        minimumSize: const Size(0, 48),
        side: BorderSide.none,
        shape: pill,
        textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: t.ink,
        shape: pill,
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    // Control segmentado: pista gris con la opción activa en una píldora blanca.
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: t.pressed,
        foregroundColor: t.muted,
        selectedBackgroundColor: t.card,
        selectedForegroundColor: t.ink,
        side: BorderSide.none,
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        shape: pill,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStatePropertyAll(t.card),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? t.ink : t.lineStrong,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: t.ink,
      contentTextStyle: TextStyle(color: t.onInk, fontSize: 14),
      actionTextColor: t.onInk,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: t.ink,
      linearTrackColor: t.line,
    ),
  );
}
