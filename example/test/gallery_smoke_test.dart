import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex_app/pages/catalog/catalog_home_page.dart';
import 'package:plex_app/pages/inputs/input_pages.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: ThemeData(
      useMaterial3: true,
      extensions: <ThemeExtension<dynamic>>[PlexThemeData.fallback()],
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('catalog home builds', (WidgetTester tester) async {
    await tester.pumpWidget(_wrap(const CatalogHomePage()));
    await tester.pump();
    expect(find.text('Plex Gallery'), findsOneWidget);
    expect(find.text('Search widgets'), findsOneWidget);
  });

  testWidgets('input page builds', (WidgetTester tester) async {
    await tester.pumpWidget(_wrap(const FormFieldInputPage()));
    await tester.pump();
    expect(find.text('PlexFormFieldInput'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);
  });
}
