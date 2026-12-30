import 'package:ledgerly/core/providers/app_providers.dart';
import 'package:ledgerly/features/quotations/data/datasource/quotation_remote_datasource.dart';
import 'package:ledgerly/features/quotations/data/repositories/quotation_repository_impl.dart';
import 'package:ledgerly/features/quotations/domain/entities/quotation_entity.dart';
import 'package:ledgerly/features/quotations/domain/repositories/quotation_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'quotation_providers.g.dart';

@riverpod
QuotationRemoteDatasource quotationRemoteDatasource(Ref ref) {
  return QuotationRemoteDatasource(ref.watch(supabaseClientProvider));
}

@riverpod
QuotationRepository quotationRepository(Ref ref) {
  return QuotationRepositoryImpl(ref.watch(quotationRemoteDatasourceProvider));
}

@riverpod
Future<List<QuotationEntity>> getAllQuotations(Ref ref) {
  return ref.watch(quotationRepositoryProvider).getQuotations();
}

@riverpod
Future<List<QuotationEntity>> getQuotationsByClient(Ref ref, int clientId) {
  return ref.watch(quotationRepositoryProvider).getQuotationsByClient(clientId);
}

@riverpod
class QuotationSearchQuery extends _$QuotationSearchQuery {
  @override
  String build() => '';

  void setSearchQuery(String query) {
    state = query;
  }
}
