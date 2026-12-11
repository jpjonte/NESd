import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'gamepad_input.g.dart';

@JsonSerializable()
@immutable
class const GamepadInput({
  required final String id,
  required final int direction,
  final String? label,
}) {
  factory fromJson(Map<String, dynamic> json) => _$GamepadInputFromJson(json);

  Map<String, dynamic> toJson() => _$GamepadInputToJson(this);

  @override
  bool operator ==(Object other) {
    return other is GamepadInput &&
        id == other.id &&
        direction == other.direction;
  }

  @override
  int get hashCode => Object.hash(id, direction);
}
