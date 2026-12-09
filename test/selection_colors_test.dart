import 'package:devlink/app/app_theme.dart';
import 'package:devlink/app/selection_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('선택 색은 테마의 Primary에서 파생되며 텍스트 대비를 확보한다', () {
    final scheme = devLinkTheme.colorScheme;
    final colors = SelectionColors(scheme);
    const selected = {WidgetState.selected};
    const disabled = {WidgetState.disabled, WidgetState.selected};
    expect(scheme.primary, devLinkInk);
    expect(colors.selectedSurface, isNot(scheme.surface));
    expect(colors.foreground(selected, scheme.onSurface), scheme.primary);
    expect(colors.background(disabled, scheme.surface), colors.disabledSurface);
    final contrast =
        (colors.selectedSurface.computeLuminance() + .05) /
        (scheme.primary.computeLuminance() + .05);
    expect(contrast, greaterThanOrEqualTo(4.5));
    final border = colors.border(BorderSide.none);
    expect(border.resolve(selected)?.color, colors.selectedBorder);
    expect(border.resolve({...selected, WidgetState.focused})?.width, 2);
    expect(colors.overlay.resolve({WidgetState.pressed}), isNotNull);
    expect(colors.overlay.resolve(disabled), isNull);
    expect(
      devLinkTheme.checkboxTheme.fillColor!.resolve(selected),
      scheme.primary,
    );
    expect(
      devLinkTheme.navigationBarTheme.indicatorColor,
      colors.selectedSurface,
    );
    expect(devLinkTheme.tabBarTheme.indicatorColor, scheme.primary);
  });

  testWidgets('FilterChip와 ChoiceChip이 선택된 라벨에 공통 색을 적용한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: Scaffold(
          body: Column(
            children: [
              FilterChip(
                label: const Text('선택한 기술'),
                selected: true,
                onSelected: (_) {},
              ),
              ChoiceChip(
                label: const Text('선택한 역할'),
                selected: true,
                onSelected: (_) {},
              ),
              const FilterChip(
                label: Text('사용 불가'),
                selected: true,
                onSelected: null,
              ),
            ],
          ),
        ),
      ),
    );
    Color? labelColor(String label) =>
        DefaultTextStyle.of(tester.element(find.text(label))).style.color;
    final colors = SelectionColors(devLinkTheme.colorScheme);
    expect(labelColor('선택한 기술'), devLinkInk);
    expect(labelColor('선택한 역할'), devLinkInk);
    expect(labelColor('사용 불가'), colors.disabledForeground);
  });
}
