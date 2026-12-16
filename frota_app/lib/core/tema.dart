import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// Tema visual do app: superfícies translúcidas ("vidro"), cantos arredondados,
/// sem sombras pesadas e com bordas finas. Toda a aparência fica centralizada
/// aqui para as telas não precisarem repetir estilo.
class TemaApp {
  TemaApp._();

  static const semente = Color(0xFF0F766E); // verde-petróleo

  static const raio = 16.0;
  static const raioPequeno = 12.0;

  static ThemeData criar(Brightness brilho) {
    final escuro = brilho == Brightness.dark;
    final base = ColorScheme.fromSeed(seedColor: semente, brightness: brilho);
    final cores = base.copyWith(
      surface: escuro ? const Color(0xFF0E1416) : const Color(0xFFF6F8F8),
    );

    // Superfícies translúcidas: deixam o fundo em degradê aparecer por trás.
    final vidro = corVidro(cores, escuro);
    final borda = corBorda(cores, escuro);
    final textoSuave = cores.onSurfaceVariant;

    final textTheme = ThemeData(useMaterial3: true, colorScheme: cores).textTheme;

    final titulo = textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3);

    return ThemeData(
      useMaterial3: true,
      brightness: brilho,
      colorScheme: cores,
      textTheme: textTheme.copyWith(
        headlineSmall: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
        titleLarge: titulo,
        titleMedium: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        titleSmall: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        bodySmall: textTheme.bodySmall?.copyWith(color: textoSuave),
      ),
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: cores.surface,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      }),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        foregroundColor: cores.onSurface,
        titleTextStyle: titulo?.copyWith(color: cores.onSurface, fontSize: 22),
      ),
      cardTheme: CardThemeData(
        color: vidro,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(raio),
          side: BorderSide(color: borda),
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(raioPequeno)),
        titleTextStyle:
            textTheme.titleSmall?.copyWith(fontSize: 15, fontWeight: FontWeight.w600, color: cores.onSurface),
        subtitleTextStyle: textTheme.bodyMedium?.copyWith(color: textoSuave),
        iconColor: textoSuave,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: vidro,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(raioPequeno),
          borderSide: BorderSide(color: borda),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(raioPequeno),
          borderSide: BorderSide(color: borda),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(raioPequeno),
          borderSide: BorderSide(color: cores.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(raioPequeno),
          borderSide: BorderSide(color: cores.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(raioPequeno),
          borderSide: BorderSide(color: cores.error, width: 1.6),
        ),
        labelStyle: TextStyle(color: textoSuave),
        prefixIconColor: textoSuave,
        suffixIconColor: textoSuave,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(raioPequeno)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: BorderSide(color: borda),
          backgroundColor: vidro,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(raioPequeno)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(raioPequeno)),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 2,
        focusElevation: 2,
        hoverElevation: 4,
        highlightElevation: 2,
        backgroundColor: cores.primary,
        foregroundColor: cores.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(raio)),
        extendedTextStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: vidro,
        selectedColor: cores.primary.withValues(alpha: escuro ? 0.30 : 0.14),
        side: BorderSide(color: borda),
        shape: const StadiumBorder(),
        showCheckmark: false,
        labelStyle: TextStyle(color: cores.onSurface, fontWeight: FontWeight.w500),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        labelPadding: const EdgeInsets.symmetric(horizontal: 14),
        indicator: BoxDecoration(
          color: cores.primary.withValues(alpha: escuro ? 0.25 : 0.12),
          borderRadius: BorderRadius.circular(raioPequeno),
        ),
        labelColor: cores.primary,
        unselectedLabelColor: textoSuave,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        splashBorderRadius: BorderRadius.circular(raioPequeno),
        overlayColor: WidgetStatePropertyAll(cores.primary.withValues(alpha: 0.06)),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: cores.primary.withValues(alpha: escuro ? 0.28 : 0.14),
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(raioPequeno)),
        selectedIconTheme: IconThemeData(color: cores.primary),
        unselectedIconTheme: IconThemeData(color: textoSuave),
        selectedLabelTextStyle: TextStyle(color: cores.primary, fontWeight: FontWeight.w600),
        unselectedLabelTextStyle: TextStyle(color: textoSuave),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: escuro ? const Color(0xD9131B1D) : const Color(0xCCFFFFFF),
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: escuro ? const Color(0xFF162022) : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: escuro ? const Color(0xFF162022) : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(raioPequeno),
          side: BorderSide(color: borda),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(raioPequeno)),
      ),
      dividerTheme: DividerThemeData(color: borda, thickness: 1, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        linearTrackColor: Colors.transparent,
        linearMinHeight: 2,
        color: cores.primary,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: cores.inverseSurface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingTextStyle: TextStyle(color: textoSuave, fontWeight: FontWeight.w600, fontSize: 13),
        dividerThickness: 0.6,
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStatePropertyAll(borda),
      ),
    );
  }

  /// Cor de superfície translúcida usada em cards, campos e menus.
  static Color corVidro(ColorScheme cores, bool escuro) =>
      escuro ? Colors.white.withValues(alpha: 0.05) : Colors.white.withValues(alpha: 0.72);

  /// Borda fininha que contorna as superfícies de vidro.
  static Color corBorda(ColorScheme cores, bool escuro) =>
      escuro ? Colors.white.withValues(alpha: 0.09) : cores.outlineVariant.withValues(alpha: 0.55);
}
