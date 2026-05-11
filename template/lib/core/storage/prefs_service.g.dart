// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prefs_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferences,
          SharedPreferences,
          SharedPreferences
        >
    with $Provider<SharedPreferences> {
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferences create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferences>(value),
    );
  }
}

String _$sharedPreferencesHash() => r'464c91ce8204f6628cd19117e243eafd4e18e4ad';

@ProviderFor(prefsService)
final prefsServiceProvider = PrefsServiceProvider._();

final class PrefsServiceProvider
    extends $FunctionalProvider<PrefsService, PrefsService, PrefsService>
    with $Provider<PrefsService> {
  PrefsServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'prefsServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$prefsServiceHash();

  @$internal
  @override
  $ProviderElement<PrefsService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PrefsService create(Ref ref) {
    return prefsService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PrefsService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PrefsService>(value),
    );
  }
}

String _$prefsServiceHash() => r'1f7f6797480a57500855e7e41d68ee59b3bd19a2';
