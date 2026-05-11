// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dio_client.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(refreshTokensCallback)
final refreshTokensCallbackProvider = RefreshTokensCallbackProvider._();

final class RefreshTokensCallbackProvider
    extends
        $FunctionalProvider<
          RefreshTokensCallback,
          RefreshTokensCallback,
          RefreshTokensCallback
        >
    with $Provider<RefreshTokensCallback> {
  RefreshTokensCallbackProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'refreshTokensCallbackProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$refreshTokensCallbackHash();

  @$internal
  @override
  $ProviderElement<RefreshTokensCallback> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RefreshTokensCallback create(Ref ref) {
    return refreshTokensCallback(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RefreshTokensCallback value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RefreshTokensCallback>(value),
    );
  }
}

String _$refreshTokensCallbackHash() =>
    r'ead2c53bfc7b3324bdce3cb6f55726e47a98e424';

@ProviderFor(onAuthFailureCallback)
final onAuthFailureCallbackProvider = OnAuthFailureCallbackProvider._();

final class OnAuthFailureCallbackProvider
    extends
        $FunctionalProvider<
          OnAuthFailureCallback,
          OnAuthFailureCallback,
          OnAuthFailureCallback
        >
    with $Provider<OnAuthFailureCallback> {
  OnAuthFailureCallbackProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onAuthFailureCallbackProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onAuthFailureCallbackHash();

  @$internal
  @override
  $ProviderElement<OnAuthFailureCallback> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OnAuthFailureCallback create(Ref ref) {
    return onAuthFailureCallback(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnAuthFailureCallback value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnAuthFailureCallback>(value),
    );
  }
}

String _$onAuthFailureCallbackHash() =>
    r'b40438c6393977f7a95b8e20fa6792b0dc04c5fb';

@ProviderFor(cacheStore)
final cacheStoreProvider = CacheStoreProvider._();

final class CacheStoreProvider
    extends $FunctionalProvider<MemCacheStore, MemCacheStore, MemCacheStore>
    with $Provider<MemCacheStore> {
  CacheStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cacheStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cacheStoreHash();

  @$internal
  @override
  $ProviderElement<MemCacheStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MemCacheStore create(Ref ref) {
    return cacheStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MemCacheStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MemCacheStore>(value),
    );
  }
}

String _$cacheStoreHash() => r'781197b10dd1b0c6552b63bbacc4e0e51759555e';

@ProviderFor(dio)
final dioProvider = DioProvider._();

final class DioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  DioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioHash() => r'05cb6ef383403697d88d4be60a3a69e68de44896';
