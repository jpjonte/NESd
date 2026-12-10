import 'package:freezed_annotation/freezed_annotation.dart';

part 'crt_filter_settings.freezed.dart';
part 'crt_filter_settings.g.dart';

@freezed
sealed class CrtFilterSettings with _$CrtFilterSettings {
  const factory({
    @Default(0.35) double scanlineIntensity,
    @Default(0.25) double maskStrength,
    @Default(0.0) double curvature,
  }) = _CrtFilterSettings;

  factory fromJson(Map<String, dynamic> json) =>
      _$CrtFilterSettingsFromJson(json);
}
