import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nesd/ui/emulator/input/intents.dart';
import 'package:nesd/ui/file_picker/file_system/filesystem.dart';
import 'package:nesd/ui/file_picker/file_system/memory_storage_filesystem.dart';
import 'package:nesd/ui/file_picker/file_system/storage_filesystem.dart';
import 'package:nesd/ui/settings/controls/binding_tile.dart';
import 'package:nesd/ui/settings/graphics/palette/palette_dropdown.dart';
import 'package:nesd/ui/settings/navigation/settings_category_content.dart';
import 'package:nesd/ui/settings/navigation/settings_category_list.dart';
import 'package:nesd/ui/settings/navigation/settings_category_page.dart';
import 'package:nesd/ui/settings/navigation/settings_navigation.dart';
import 'package:nesd/ui/settings/navigation/settings_structure.dart';
import 'package:nesd/ui/settings/navigation/stacked_settings.dart';
import 'package:nesd/ui/settings/search/settings_search_field.dart';
import 'package:nesd/ui/settings/search/settings_search_results.dart';
import 'package:nesd/ui/settings/shared_preferences.dart';
import 'package:nesd/ui/theme/light.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/focus.dart';
import '../../../helpers/fonts.dart';

class _FakeFilesystem extends Mock implements Filesystem;

void main() {
  Finder content(SettingsCategory category) => find.byWidgetPredicate(
    (w) => w is SettingsCategoryContent && w.category == category,
  );

  Finder section(String id) => find.byWidgetPredicate(
    (w) => w is SettingsSectionView && w.section.id == id,
  );

  Future<ProviderContainer> pumpStacked(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final prefs = await SharedPreferences.getInstance();

    tester.view.physicalSize =
        const Size(400, 800) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);

    await loadAppFonts();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          storageFilesystemProvider.overrideWithValue(
            MemoryStorageFilesystem(),
          ),
          filesystemProvider.overrideWithValue(_FakeFilesystem()),
        ],
        child: MaterialApp(
          theme: nesdThemeLight,
          home: const Scaffold(body: StackedSettings()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    return ProviderScope.containerOf(
      tester.element(find.byType(StackedSettings)),
    );
  }

  Future<void> openCategory(
    WidgetTester tester,
    SettingsCategory category,
  ) async {
    await tester.tap(find.byKey(SettingsCategoryList.rowKey(category)));
    await tester.pumpAndSettle();
  }

  testWidgets('starts on the category list with section subtitles', (
    tester,
  ) async {
    await pumpStacked(tester);

    for (final category in SettingsCategory.values) {
      expect(find.byKey(SettingsCategoryList.rowKey(category)), findsOneWidget);
    }

    expect(find.byKey(SettingsCategoryList.aboutKey), findsOneWidget);
    expect(find.text('Saves · Emulation · Appearance'), findsOneWidget);
    expect(find.byType(SettingsCategoryPage), findsNothing);
    expect(
      focusInside(
        tester,
        find.byKey(SettingsCategoryList.rowKey(SettingsCategory.general)),
      ),
      isTrue,
    );
  });

  testWidgets('a row opens the category page with section chips', (
    tester,
  ) async {
    final container = await pumpStacked(tester);

    await openCategory(tester, SettingsCategory.video);

    expect(find.byType(SettingsCategoryList), findsNothing);
    expect(content(SettingsCategory.video), findsOneWidget);
    expect(
      find.byKey(SettingsCategoryPage.chipKey('video.palette')),
      findsOneWidget,
    );
    expect(
      container.read(settingsNavigationProvider).category,
      SettingsCategory.video,
    );
    expect(
      focusInside(tester, content(SettingsCategory.video)),
      isTrue,
      reason: 'the page autofocuses its first tile',
    );
  });

  testWidgets('the advanced category has a chip per section', (tester) async {
    await pumpStacked(tester);

    await openCategory(tester, SettingsCategory.advanced);

    expect(find.byType(ActionChip), findsNWidgets(2));
    expect(
      find.byKey(SettingsCategoryPage.chipKey('advanced.backup')),
      findsOneWidget,
    );
    expect(content(SettingsCategory.advanced), findsOneWidget);
  });

  testWidgets('a chip scrolls its section into view and focuses it', (
    tester,
  ) async {
    await pumpStacked(tester);

    await openCategory(tester, SettingsCategory.video);

    final chip = find.byKey(SettingsCategoryPage.chipKey('video.palette'));

    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pumpAndSettle();

    final viewport = tester.getRect(find.byType(StackedSettings));

    expect(
      tester.getRect(find.byType(PaletteDropdown)).top,
      lessThan(viewport.bottom),
    );
    expect(focusInside(tester, section('video.palette')), isTrue);
  });

  testWidgets('popping the route returns to the list and refocuses the row', (
    tester,
  ) async {
    final container = await pumpStacked(tester);

    await openCategory(tester, SettingsCategory.video);

    final popped = await Navigator.of(
      tester.element(find.byType(SettingsCategoryPage)),
    ).maybePop();
    await tester.pumpAndSettle();

    expect(popped, isTrue, reason: 'PopScope consumed the pop');
    expect(find.byType(SettingsCategoryList), findsOneWidget);
    expect(container.read(settingsNavigationProvider).category, isNull);
    expect(
      focusInside(
        tester,
        find.byKey(SettingsCategoryList.rowKey(SettingsCategory.video)),
      ),
      isTrue,
    );
  });

  testWidgets('a category re-entered mid-animation keeps its own keys', (
    tester,
  ) async {
    await pumpStacked(tester);

    await openCategory(tester, SettingsCategory.video);

    final page = tester.element(find.byType(SettingsCategoryPage));

    Actions.invoke(page, const NextTabIntent());
    await tester.pump();

    Actions.invoke(page, const PreviousTabIntent());
    await tester.pump();
    await tester.pumpAndSettle();

    expect(
      tester.takeException(),
      isNull,
      reason: 'the outgoing page must not share section keys with the new one',
    );
    expect(content(SettingsCategory.video), findsOneWidget);
  });

  testWidgets('tab intents switch category pages but not the list', (
    tester,
  ) async {
    final container = await pumpStacked(tester);

    Actions.maybeInvoke(
      tester.element(
        find.byKey(SettingsCategoryList.rowKey(SettingsCategory.general)),
      ),
      const NextTabIntent(),
    );
    await tester.pumpAndSettle();

    expect(container.read(settingsNavigationProvider).category, isNull);

    await openCategory(tester, SettingsCategory.general);

    Actions.invoke(
      tester.element(content(SettingsCategory.general)),
      const NextTabIntent(),
    );
    await tester.pumpAndSettle();

    expect(content(SettingsCategory.video), findsOneWidget);
  });

  const startId = 'controls.bindings.player2/Controller 2 Start';

  final searchField = find.byKey(SettingsSearchField.fieldKey);

  Finder bindingTile(String title) => find.byWidgetPredicate(
    (w) => w is BindingTile && w.action.title == title,
  );

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(searchField, query);
    await tester.pumpAndSettle();
  }

  testWidgets('typing turns the category list into results', (tester) async {
    await pumpStacked(tester);

    await search(tester, 'player 2 start');

    expect(find.byKey(SettingsSearchResults.rowKey(startId)), findsOneWidget);
    expect(
      find.byKey(SettingsCategoryList.rowKey(SettingsCategory.general)),
      findsNothing,
    );

    await tester.tap(find.byKey(SettingsSearchField.clearKey));
    await tester.pumpAndSettle();

    expect(
      find.byKey(SettingsCategoryList.rowKey(SettingsCategory.general)),
      findsOneWidget,
    );
  });

  testWidgets('a result opens the page with the entry visible and focused', (
    tester,
  ) async {
    final container = await pumpStacked(tester);

    await search(tester, 'player 2 start');
    await tester.tap(find.byKey(SettingsSearchResults.rowKey(startId)));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsCategoryPage), findsOneWidget);
    expect(
      container.read(settingsNavigationProvider).category,
      SettingsCategory.controls,
    );

    final tile = bindingTile('Controller 2 Start');
    final viewport = tester.getRect(find.byType(StackedSettings));

    expect(tile, findsOneWidget);
    expect(tester.getRect(tile).top, greaterThanOrEqualTo(viewport.top));
    expect(tester.getRect(tile).bottom, lessThanOrEqualTo(viewport.bottom));
    expect(focusInside(tester, tile), isTrue);
  });

  testWidgets('submitting the field opens the top result', (tester) async {
    final container = await pumpStacked(tester);

    await search(tester, 'player 2 start');

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.byType(SettingsCategoryPage), findsOneWidget);
    expect(
      container.read(settingsNavigationProvider).category,
      SettingsCategory.controls,
    );
    expect(focusInside(tester, bindingTile('Controller 2 Start')), isTrue);
  });

  testWidgets('going back keeps the results and focuses the first one', (
    tester,
  ) async {
    final container = await pumpStacked(tester);

    await search(tester, 'player 2 start');
    await tester.tap(find.byKey(SettingsSearchResults.rowKey(startId)));
    await tester.pumpAndSettle();

    await Navigator.of(tester.element(find.byType(SettingsCategoryPage)))
        .maybePop();
    await tester.pumpAndSettle();

    expect(find.byType(SettingsCategoryList), findsOneWidget);
    expect(container.read(settingsNavigationProvider).query, 'player 2 start');
    expect(find.byKey(SettingsSearchResults.rowKey(startId)), findsOneWidget);
    expect(
      focusInside(tester, find.byKey(SettingsSearchResults.rowKey(startId))),
      isTrue,
    );
  });

  testWidgets('stepping categories after a search does not rescroll', (
    tester,
  ) async {
    await pumpStacked(tester);

    await search(tester, 'player 2 start');
    await tester.tap(find.byKey(SettingsSearchResults.rowKey(startId)));
    await tester.pumpAndSettle();

    Actions.invoke(
      tester.element(find.byType(SettingsCategoryPage)),
      const NextTabIntent(),
    );
    await tester.pumpAndSettle();

    Actions.invoke(
      tester.element(find.byType(SettingsCategoryPage)),
      const PreviousTabIntent(),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(content(SettingsCategory.controls), findsOneWidget);
    expect(
      focusInside(tester, content(SettingsCategory.controls)),
      isTrue,
      reason: 'a re-entered page focuses its first tile like before',
    );
    expect(focusInside(tester, bindingTile('Controller 2 Start')), isFalse);
  });

  testWidgets('dismiss on a search result clears the search', (tester) async {
    final container = await pumpStacked(tester);

    await search(tester, 'player 2 start');

    final row = find.byKey(SettingsSearchResults.rowKey(startId));

    focusInto(tester, row);
    await tester.pumpAndSettle();

    Actions.invoke(tester.element(row), const DismissIntent());
    await tester.pumpAndSettle();

    expect(container.read(settingsNavigationProvider).query, isEmpty);
    expect(find.byType(SettingsSearchResults), findsNothing);
    expect(
      focusInside(
        tester,
        find.byKey(SettingsCategoryList.rowKey(SettingsCategory.general)),
      ),
      isTrue,
    );
  });
}
