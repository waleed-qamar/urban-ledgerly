// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(quotationRemoteDatasource)
const quotationRemoteDatasourceProvider = QuotationRemoteDatasourceProvider._();

final class QuotationRemoteDatasourceProvider
    extends
        $FunctionalProvider<
          QuotationRemoteDatasource,
          QuotationRemoteDatasource,
          QuotationRemoteDatasource
        >
    with $Provider<QuotationRemoteDatasource> {
  const QuotationRemoteDatasourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quotationRemoteDatasourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quotationRemoteDatasourceHash();

  @$internal
  @override
  $ProviderElement<QuotationRemoteDatasource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  QuotationRemoteDatasource create(Ref ref) {
    return quotationRemoteDatasource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QuotationRemoteDatasource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QuotationRemoteDatasource>(value),
    );
  }
}

String _$quotationRemoteDatasourceHash() =>
    r'a1dcbf14d025cd76f33a62b16f6041f39231db15';

@ProviderFor(quotationRepository)
const quotationRepositoryProvider = QuotationRepositoryProvider._();

final class QuotationRepositoryProvider
    extends
        $FunctionalProvider<
          QuotationRepository,
          QuotationRepository,
          QuotationRepository
        >
    with $Provider<QuotationRepository> {
  const QuotationRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quotationRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quotationRepositoryHash();

  @$internal
  @override
  $ProviderElement<QuotationRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  QuotationRepository create(Ref ref) {
    return quotationRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QuotationRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QuotationRepository>(value),
    );
  }
}

String _$quotationRepositoryHash() =>
    r'5d643450c2f6d740a27a22f1688815c02f107e91';

@ProviderFor(getAllQuotations)
const getAllQuotationsProvider = GetAllQuotationsProvider._();

final class GetAllQuotationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<QuotationEntity>>,
          List<QuotationEntity>,
          FutureOr<List<QuotationEntity>>
        >
    with
        $FutureModifier<List<QuotationEntity>>,
        $FutureProvider<List<QuotationEntity>> {
  const GetAllQuotationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getAllQuotationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getAllQuotationsHash();

  @$internal
  @override
  $FutureProviderElement<List<QuotationEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<QuotationEntity>> create(Ref ref) {
    return getAllQuotations(ref);
  }
}

String _$getAllQuotationsHash() => r'7e79a0dd56143b618ab6f56df0826f41ab493ae4';

@ProviderFor(getQuotationsByClient)
const getQuotationsByClientProvider = GetQuotationsByClientFamily._();

final class GetQuotationsByClientProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<QuotationEntity>>,
          List<QuotationEntity>,
          FutureOr<List<QuotationEntity>>
        >
    with
        $FutureModifier<List<QuotationEntity>>,
        $FutureProvider<List<QuotationEntity>> {
  const GetQuotationsByClientProvider._({
    required GetQuotationsByClientFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'getQuotationsByClientProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$getQuotationsByClientHash();

  @override
  String toString() {
    return r'getQuotationsByClientProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<QuotationEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<QuotationEntity>> create(Ref ref) {
    final argument = this.argument as int;
    return getQuotationsByClient(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GetQuotationsByClientProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$getQuotationsByClientHash() =>
    r'7d708c9e24e175c5ab62da18fa30e8cd5a75a515';

final class GetQuotationsByClientFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<QuotationEntity>>, int> {
  const GetQuotationsByClientFamily._()
    : super(
        retry: null,
        name: r'getQuotationsByClientProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GetQuotationsByClientProvider call(int clientId) =>
      GetQuotationsByClientProvider._(argument: clientId, from: this);

  @override
  String toString() => r'getQuotationsByClientProvider';
}

@ProviderFor(QuotationSearchQuery)
const quotationSearchQueryProvider = QuotationSearchQueryProvider._();

final class QuotationSearchQueryProvider
    extends $NotifierProvider<QuotationSearchQuery, String> {
  const QuotationSearchQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quotationSearchQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quotationSearchQueryHash();

  @$internal
  @override
  QuotationSearchQuery create() => QuotationSearchQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$quotationSearchQueryHash() =>
    r'700a31d01f177518b9c93560cbc679632216519f';

abstract class _$QuotationSearchQuery extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
