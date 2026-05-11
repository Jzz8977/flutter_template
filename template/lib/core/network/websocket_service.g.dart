// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'websocket_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(webSocketService)
final webSocketServiceProvider = WebSocketServiceProvider._();

final class WebSocketServiceProvider
    extends
        $FunctionalProvider<
          WebSocketService,
          WebSocketService,
          WebSocketService
        >
    with $Provider<WebSocketService> {
  WebSocketServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'webSocketServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$webSocketServiceHash();

  @$internal
  @override
  $ProviderElement<WebSocketService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WebSocketService create(Ref ref) {
    return webSocketService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WebSocketService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WebSocketService>(value),
    );
  }
}

String _$webSocketServiceHash() => r'560d933ca5d46b15f43eac678390313ec28a18ab';

/// 把 WS 服务的状态流桥接到 Riverpod。

@ProviderFor(WebSocketStateController)
final webSocketStateControllerProvider = WebSocketStateControllerProvider._();

/// 把 WS 服务的状态流桥接到 Riverpod。
final class WebSocketStateControllerProvider
    extends $NotifierProvider<WebSocketStateController, WsState> {
  /// 把 WS 服务的状态流桥接到 Riverpod。
  WebSocketStateControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'webSocketStateControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$webSocketStateControllerHash();

  @$internal
  @override
  WebSocketStateController create() => WebSocketStateController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WsState>(value),
    );
  }
}

String _$webSocketStateControllerHash() =>
    r'ce9c2d05cf166933b3c69b5ddaa0de8382fa0d64';

/// 把 WS 服务的状态流桥接到 Riverpod。

abstract class _$WebSocketStateController extends $Notifier<WsState> {
  WsState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<WsState, WsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WsState, WsState>,
              WsState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
