import 'package:flutter/material.dart';

/// Colors shared by material controls and DevLink's custom selections.
class SelectionColors {
  const SelectionColors(this.scheme);

  factory SelectionColors.of(BuildContext context) =>
      SelectionColors(Theme.of(context).colorScheme);

  final ColorScheme scheme;

  Color get selectedSurface =>
      Color.alphaBlend(scheme.primary.withValues(alpha: .12), scheme.surface);
  Color get selectedBorder =>
      Color.alphaBlend(scheme.primary.withValues(alpha: .60), scheme.surface);
  Color get disabledSurface =>
      Color.alphaBlend(scheme.onSurface.withValues(alpha: .06), scheme.surface);
  Color get disabledForeground =>
      Color.alphaBlend(scheme.onSurface.withValues(alpha: .46), scheme.surface);

  Color background(Set<WidgetState> states, Color unselected) {
    if (states.contains(WidgetState.disabled)) return disabledSurface;
    if (states.contains(WidgetState.selected)) return selectedSurface;
    return unselected;
  }

  Color foreground(Set<WidgetState> states, Color unselected) {
    if (states.contains(WidgetState.disabled)) return disabledForeground;
    if (states.contains(WidgetState.selected)) return scheme.primary;
    return unselected;
  }

  WidgetStateBorderSide border(BorderSide unselected) =>
      WidgetStateBorderSide.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return unselected;
        if (states.contains(WidgetState.focused)) {
          return BorderSide(color: scheme.primary, width: 2);
        }
        if (states.contains(WidgetState.selected)) {
          return BorderSide(color: selectedBorder);
        }
        return unselected;
      });

  TextStyle label(TextStyle style, Color unselected) => style.copyWith(
    color: WidgetStateColor.resolveWith(
      (states) => foreground(states, unselected),
    ),
  );

  WidgetStateProperty<Color?> get overlay =>
      WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return null;
        if (states.contains(WidgetState.focused)) {
          return scheme.primary.withValues(alpha: .16);
        }
        if (states.contains(WidgetState.pressed)) {
          return scheme.primary.withValues(alpha: .12);
        }
        if (states.contains(WidgetState.hovered)) {
          return scheme.primary.withValues(alpha: .08);
        }
        return null;
      });
}
