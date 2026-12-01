import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/habit.dart' show defaultHabitIcon;

/// Iconos disponibles para un hábito (Lucide). La clave es lo que se guarda.
const habitIcons = <String, IconData>{
  'book-open': LucideIcons.bookOpen,
  'pen-line': LucideIcons.penLine,
  'graduation-cap': LucideIcons.graduationCap,
  'languages': LucideIcons.languages,
  'brain': LucideIcons.brain,
  'laptop': LucideIcons.laptop,
  'code': LucideIcons.code,
  'briefcase': LucideIcons.briefcase,
  'dumbbell': LucideIcons.dumbbell,
  'footprints': LucideIcons.footprints,
  'bike': LucideIcons.bike,
  'waves': LucideIcons.waves,
  'mountain': LucideIcons.mountain,
  'flame': LucideIcons.flame,
  'heart-pulse': LucideIcons.heartPulse,
  'pill': LucideIcons.pill,
  'droplet': LucideIcons.droplet,
  'glass-water': LucideIcons.glassWater,
  'apple': LucideIcons.apple,
  'salad': LucideIcons.salad,
  'utensils': LucideIcons.utensils,
  'coffee': LucideIcons.coffee,
  'moon': LucideIcons.moon,
  'sun': LucideIcons.sun,
  'bed': LucideIcons.bed,
  'bath': LucideIcons.bath,
  'smile': LucideIcons.smile,
  'heart': LucideIcons.heart,
  'sprout': LucideIcons.sprout,
  'leaf': LucideIcons.leaf,
  'house': LucideIcons.house,
  'music': LucideIcons.music,
  'guitar': LucideIcons.guitar,
  'palette': LucideIcons.palette,
  'camera': LucideIcons.camera,
  'wallet': LucideIcons.wallet,
  'target': LucideIcons.target,
  'timer': LucideIcons.timer,
  'list-checks': LucideIcons.listChecks,
  'cigarette-off': LucideIcons.cigaretteOff,
  'wine': LucideIcons.wine,
  'candy': LucideIcons.candy,
  'smartphone': LucideIcons.smartphone,
  'gamepad': LucideIcons.gamepad2,
  'shopping-bag': LucideIcons.shoppingBag,
  'circle-dot': LucideIcons.circleDot,
};

/// Icono de [key]; si la clave no existe (datos antiguos) usa el predeterminado.
IconData habitIconData(String key) =>
    habitIcons[key] ?? habitIcons[defaultHabitIcon]!;
