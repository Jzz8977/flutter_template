// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_storage.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(chatStorage)
final chatStorageProvider = ChatStorageProvider._();

final class ChatStorageProvider
    extends $FunctionalProvider<ChatStorage, ChatStorage, ChatStorage>
    with $Provider<ChatStorage> {
  ChatStorageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatStorageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatStorageHash();

  @$internal
  @override
  $ProviderElement<ChatStorage> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChatStorage create(Ref ref) {
    return chatStorage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChatStorage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChatStorage>(value),
    );
  }
}

String _$chatStorageHash() => r'1b195284601896c4b5d53e1807158b22cfca93ba';
