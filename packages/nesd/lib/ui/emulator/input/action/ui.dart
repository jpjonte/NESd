part of '../input_action.dart';

class const OpenMenu({required super.title, required super.code})
    extends InputAction;

class const PreviousInput({required super.title, required super.code})
    extends InputAction;

class const NextInput({required super.title, required super.code})
    extends InputAction;

class const InputUp({required super.title, required super.code})
    extends InputAction;

class const InputDown({required super.title, required super.code})
    extends InputAction;

class const InputLeft({required super.title, required super.code})
    extends InputAction;

class const InputRight({required super.title, required super.code})
    extends InputAction;

class const Confirm({required super.title, required super.code})
    extends InputAction;

class const SecondaryAction({required super.title, required super.code})
    extends InputAction;

class const Sort({required super.title, required super.code})
    extends InputAction;

class const Cancel({required super.title, required super.code})
    extends InputAction;

class const PreviousTab({required super.title, required super.code})
    extends InputAction;

class const NextTab({required super.title, required super.code})
    extends InputAction;

class const MenuDecrease({required super.title, required super.code})
    extends InputAction;

class const MenuIncrease({required super.title, required super.code})
    extends InputAction;

const openMenu = OpenMenu(title: 'Open Menu', code: 'ui.openMenu');

const previousInput = PreviousInput(
  title: 'Previous Input',
  code: 'ui.previousInput',
);

const nextInput = NextInput(title: 'Next Input', code: 'ui.nextInput');

const inputUp = InputUp(title: 'Input Up', code: 'ui.inputUp');

const inputDown = InputDown(title: 'Input Down', code: 'ui.inputDown');

const inputLeft = InputLeft(title: 'Input Left', code: 'ui.inputLeft');

const inputRight = InputRight(title: 'Input Right', code: 'ui.inputRight');

const confirm = Confirm(title: 'Confirm', code: 'ui.confirm');

const secondaryAction = SecondaryAction(
  title: 'Secondary Action',
  code: 'ui.secondaryAction',
);

const sort = Sort(title: 'Sort', code: 'ui.sort');

const cancel = Cancel(title: 'Cancel', code: 'ui.cancel');

const previousTab = PreviousTab(title: 'Previous Tab', code: 'ui.previousTab');

const nextTab = NextTab(title: 'Next Tab', code: 'ui.nextTab');

const menuDecrease = MenuDecrease(
  title: 'Menu Decrease',
  code: 'ui.menuDecrease',
);

const menuIncrease = MenuIncrease(
  title: 'Menu Increase',
  code: 'ui.menuIncrease',
);
