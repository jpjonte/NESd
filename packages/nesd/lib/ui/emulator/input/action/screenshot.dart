part of '../input_action.dart';

class const ScreenshotAction({required super.title, required super.code})
    extends InputAction;

const screenshot = ScreenshotAction(
  title: 'Screenshot',
  code: 'state.screenshot',
);
