import 'package:freezed_annotation/freezed_annotation.dart';

part 'breakpoint.g.dart';

@JsonSerializable()
class Breakpoint(
  var int address, {
  var bool enabled = true,
  var bool hidden = false,
  var bool disableOnHit = false,
  var bool removeOnHit = false,
}) {
  factory fromJson(Map<String, dynamic> json) => _$BreakpointFromJson(json);

  Map<String, dynamic> toJson() => _$BreakpointToJson(this);
}
