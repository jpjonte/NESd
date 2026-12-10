// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'input_method.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RecentInputMethod)
final recentInputMethodProvider = RecentInputMethodProvider._();

final class RecentInputMethodProvider
    extends $NotifierProvider<RecentInputMethod, RecentInput> {
  RecentInputMethodProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentInputMethodProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentInputMethodHash();

  @$internal
  @override
  RecentInputMethod create() => RecentInputMethod();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecentInput value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecentInput>(value),
    );
  }
}

String _$recentInputMethodHash() => r'2b432022f92b4f1acd0eb84b5c7020ac6d8015b9';

abstract class _$RecentInputMethod extends $Notifier<RecentInput> {
  RecentInput build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RecentInput, RecentInput>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RecentInput, RecentInput>,
              RecentInput,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
