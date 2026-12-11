import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/emulator/input/action_handler.dart';
import 'package:nesd/ui/emulator/input/input_action.dart';
import 'package:nesd/ui/emulator/input/keyboard/keyboard_input_handler.dart';
import 'package:nesd/ui/settings/controls/binding.dart';

void main() {
  late KeyboardInputHandler handler;
  late List<InputActionEvent> events;

  setUp(() {
    events = [];

    final stream = ActionStream()..stream.listen(events.add);

    handler = KeyboardInputHandler(
      bindings: [
        Binding(index: 0, action: inputLeft, input: .keyboard({.arrowLeft})),
      ],
      actionStream: stream,
    );

    addTearDown(stream.dispose);
  });

  Future<void> pumpFocusedWith(
    WidgetTester tester,
    KeyboardInputHandler h,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Focus(
          autofocus: true,
          onKeyEvent: (node, event) {
            h.handleKeyEvent(event);

            return KeyEventResult.handled;
          },
          child: const SizedBox(),
        ),
      ),
    );

    await tester.pump();
  }

  Future<void> pumpFocused(WidgetTester tester) =>
      pumpFocusedWith(tester, handler);

  KeyboardInputHandler handlerWith(List<Binding> bindings) {
    final stream = ActionStream()..stream.listen(events.add);

    addTearDown(stream.dispose);

    return KeyboardInputHandler(bindings: bindings, actionStream: stream);
  }

  Binding key(InputAction action, LogicalKeyboardKey k) =>
      Binding(index: 0, action: action, input: .keyboard({k}));

  Future<bool Function()> pumpTextField(
    WidgetTester tester,
    KeyboardInputHandler h,
  ) async {
    KeyEventResult? last;

    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: Focus(
            onKeyEvent: (node, event) {
              last = h.handleKeyEvent(event) ? .handled : .ignored;

              return last!;
            },
            child: const TextField(autofocus: true),
          ),
        ),
      ),
    );
    await tester.pump();

    return () => last == KeyEventResult.handled;
  }

  testWidgets('a key repeat is swallowed while no session is open', (
    tester,
  ) async {
    await pumpFocused(tester);

    await tester.sendKeyDownEvent(.arrowLeft);
    events.clear();

    await tester.sendKeyRepeatEvent(.arrowLeft);

    expect(events, isEmpty);
  });

  testWidgets('in game a key repeat re-fires frame advance', (tester) async {
    final h = handlerWith([key(nextFrame, .keyF)]);

    await pumpFocusedWith(tester, h);

    await tester.sendKeyDownEvent(.keyF);
    events.clear();

    await tester.sendKeyRepeatEvent(.keyF);
    await tester.sendKeyRepeatEvent(.keyF);

    expect(events, hasLength(2));
    expect(events.every((e) => e.action == nextFrame), isTrue);
    expect(events.every((e) => e.value == 1.0), isTrue);
  });

  testWidgets('in game other repeats stay swallowed and handled', (
    tester,
  ) async {
    final h = handlerWith([key(nextFrame, .keyF), key(controller1A, .keyX)]);

    await pumpFocusedWith(tester, h);

    await tester.sendKeyDownEvent(.keyX);
    events.clear();

    final handled = h.handleKeyEvent(
      const KeyRepeatEvent(
        physicalKey: .keyX,
        logicalKey: .keyX,
        timeStamp: .zero,
      ),
    );

    expect(handled, isTrue);
    expect(events, isEmpty);
  });

  testWidgets('in a menu a frame advance repeat is swallowed', (tester) async {
    final h = handlerWith([key(nextFrame, .keyF)])..menuMode = true;

    await pumpFocusedWith(tester, h);

    await tester.sendKeyDownEvent(.keyF);
    events.clear();

    await tester.sendKeyRepeatEvent(.keyF);

    expect(events, isEmpty);
  });

  testWidgets('a key repeat re-fires the held action while scrubbing', (
    tester,
  ) async {
    handler.scrubOpen = true;

    await pumpFocused(tester);

    await tester.sendKeyDownEvent(.arrowLeft);
    events.clear();

    await tester.sendKeyRepeatEvent(.arrowLeft);
    await tester.sendKeyRepeatEvent(.arrowLeft);

    expect(events, hasLength(2));
    expect(events.every((e) => e.action == inputLeft), isTrue);
    expect(events.every((e) => e.value == 1.0), isTrue);
  });

  testWidgets('in a menu a key repeat re-fires a navigation action', (
    tester,
  ) async {
    handler.menuMode = true;

    await pumpFocused(tester);

    await tester.sendKeyDownEvent(.arrowLeft);
    events.clear();

    await tester.sendKeyRepeatEvent(.arrowLeft);

    expect(events, hasLength(1));
    expect(events.single.action, inputLeft);
  });

  testWidgets('in a menu a key repeat of a non-navigation action is dropped', (
    tester,
  ) async {
    final h = handlerWith([key(confirm, .enter)])..menuMode = true;

    await tester.pumpWidget(
      MaterialApp(
        home: Focus(
          autofocus: true,
          onKeyEvent: (node, event) {
            h.handleKeyEvent(event);

            return .handled;
          },
          child: const SizedBox(),
        ),
      ),
    );
    await tester.pump();

    await tester.sendKeyDownEvent(.enter);
    events.clear();

    await tester.sendKeyRepeatEvent(.enter);

    expect(events, isEmpty);
  });

  testWidgets('handleKeyEvent reports whether a binding consumed the key', (
    tester,
  ) async {
    final h = handlerWith([key(inputLeft, .arrowLeft)]);
    late bool consumed;

    await tester.pumpWidget(
      MaterialApp(
        home: Focus(
          autofocus: true,
          onKeyEvent: (node, event) {
            consumed = h.handleKeyEvent(event);

            return .handled;
          },
          child: const SizedBox(),
        ),
      ),
    );
    await tester.pump();

    await tester.sendKeyDownEvent(.arrowLeft);
    expect(consumed, isTrue);

    await tester.sendKeyDownEvent(.keyQ);
    expect(consumed, isFalse);
  });

  testWidgets('a text field keeps its editing keys but not navigation', (
    tester,
  ) async {
    final h = handlerWith([
      key(cancel, .backspace),
      key(inputLeft, .arrowLeft),
      key(nextInput, .arrowDown),
      key(confirm, .enter),
      key(openMenu, .escape),
    ])..menuMode = true;

    final handled = await pumpTextField(tester, h);

    await tester.sendKeyDownEvent(.backspace);
    expect(events, isEmpty, reason: 'backspace belongs to the editor');
    expect(handled(), isFalse);

    await tester.sendKeyDownEvent(.arrowLeft);
    expect(events, isEmpty, reason: 'left moves the caret');

    await tester.sendKeyDownEvent(.arrowDown);
    expect(events.map((e) => e.action), [nextInput]);
    expect(handled(), isTrue);

    events.clear();
    await tester.sendKeyDownEvent(.enter);
    expect(events.map((e) => e.action), [confirm]);

    events.clear();
    await tester.sendKeyDownEvent(.escape);
    expect(events.map((e) => e.action), [openMenu]);
  });

  testWidgets('the text field rule also applies in game', (tester) async {
    final h = handlerWith([key(cancel, .backspace)]);

    await pumpTextField(tester, h);

    await tester.sendKeyDownEvent(.backspace);

    expect(events, isEmpty);
  });

  testWidgets('a held editing key never repeats into a menu action', (
    tester,
  ) async {
    final h = handlerWith([
      key(inputLeft, .arrowLeft),
      key(nextInput, .arrowDown),
    ])..menuMode = true;

    await pumpTextField(tester, h);

    await tester.sendKeyDownEvent(.arrowLeft);
    await tester.sendKeyRepeatEvent(.arrowLeft);
    expect(events, isEmpty, reason: 'left belongs to the caret, held or not');

    await tester.sendKeyUpEvent(.arrowLeft);
    await tester.sendKeyDownEvent(.arrowDown);
    events.clear();

    await tester.sendKeyRepeatEvent(.arrowDown);
    expect(events.map((e) => e.action), [nextInput]);
  });

  testWidgets('in a menu, keys bound only to in-game actions fall through', (
    tester,
  ) async {
    final h = handlerWith([key(controller1A, .keyZ)])..menuMode = true;
    late bool consumed;

    await tester.pumpWidget(
      MaterialApp(
        home: Focus(
          autofocus: true,
          onKeyEvent: (node, event) {
            consumed = h.handleKeyEvent(event);

            return .handled;
          },
          child: const SizedBox(),
        ),
      ),
    );
    await tester.pump();

    await tester.sendKeyDownEvent(.keyZ);

    expect(events, isEmpty);
    expect(consumed, isFalse);

    h.menuMode = false;
    await tester.sendKeyUpEvent(.keyZ);
    await tester.sendKeyDownEvent(.keyZ);

    expect(events.map((e) => e.action), [controller1A]);
  });

  Future<void> pumpHandler(WidgetTester tester, KeyboardInputHandler h) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Focus(
          autofocus: true,
          onKeyEvent: (node, event) {
            h.handleKeyEvent(event);

            return .handled;
          },
          child: const SizedBox(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('in a menu a bare modifier binding fires on release', (
    tester,
  ) async {
    final h = handlerWith([key(secondaryAction, .shift)])..menuMode = true;

    await pumpHandler(tester, h);

    await tester.sendKeyDownEvent(.shift);
    expect(events, isEmpty);

    await tester.sendKeyUpEvent(.shift);
    expect(events.map((e) => (e.action, e.value)), [
      (secondaryAction, 1.0),
      (secondaryAction, 0.0),
    ]);
  });

  testWidgets(
    'in a menu a modifier that completed a chord does not fire on its own',
    (tester) async {
      final h = handlerWith([
        key(secondaryAction, .shift),
        Binding(
          index: 0,
          action: previousTab,
          input: .keyboard({.shift, .tab}),
        ),
      ])..menuMode = true;

      await pumpHandler(tester, h);

      await tester.sendKeyDownEvent(.shift);
      expect(events, isEmpty);

      await tester.sendKeyDownEvent(.tab);
      expect(events.map((e) => (e.action, e.value)), [(previousTab, 1.0)]);

      events.clear();
      await tester.sendKeyUpEvent(.tab);
      expect(events.map((e) => (e.action, e.value)), [(previousTab, 0.0)]);

      events.clear();
      await tester.sendKeyUpEvent(.shift);
      expect(events, isEmpty);
    },
  );

  testWidgets('in game a bare modifier binding still fires on press', (
    tester,
  ) async {
    final h = handlerWith([
      key(secondaryAction, .shift),
      Binding(index: 0, action: previousTab, input: .keyboard({.shift, .tab})),
    ]);

    await pumpHandler(tester, h);

    await tester.sendKeyDownEvent(.shift);

    expect(events.map((e) => (e.action, e.value)), [(secondaryAction, 1.0)]);
  });

  testWidgets('a pending modifier survives the release of an unrelated key', (
    tester,
  ) async {
    final h = handlerWith([key(secondaryAction, .shift)])..menuMode = true;

    await pumpHandler(tester, h);

    await tester.sendKeyDownEvent(.shift);
    expect(events, isEmpty);

    await tester.sendKeyDownEvent(.keyQ);
    expect(events, isEmpty);

    await tester.sendKeyUpEvent(.keyQ);
    expect(events, isEmpty);

    await tester.sendKeyUpEvent(.shift);
    expect(events.map((e) => (e.action, e.value)), [
      (secondaryAction, 1.0),
      (secondaryAction, 0.0),
    ]);
  });

  testWidgets('a second held modifier does not release a pending one', (
    tester,
  ) async {
    final h = handlerWith([key(secondaryAction, .shift)])..menuMode = true;

    await pumpHandler(tester, h);

    await tester.sendKeyDownEvent(.shift);
    expect(events, isEmpty);

    await tester.sendKeyDownEvent(.control);
    expect(events, isEmpty);

    await tester.sendKeyUpEvent(.control);
    expect(events, isEmpty);

    await tester.sendKeyUpEvent(.shift);
    expect(events.map((e) => (e.action, e.value)), [
      (secondaryAction, 1.0),
      (secondaryAction, 0.0),
    ]);
  });

  testWidgets('a modifier-only classification uses the matched keys', (
    tester,
  ) async {
    final h = handlerWith([
      key(secondaryAction, .shift),
      key(secondaryAction, .keyQ),
    ])..menuMode = true;

    await pumpHandler(tester, h);

    await tester.sendKeyDownEvent(.keyQ);
    expect(events.map((e) => (e.action, e.value)), [(secondaryAction, 1.0)]);

    events.clear();
    await tester.sendKeyUpEvent(.keyQ);
    expect(events.map((e) => (e.action, e.value)), [(secondaryAction, 0.0)]);
  });
}
