import 'package:ledgerly/features/quotations/data/datasource/quotation_remote_datasource.dart';
import 'package:ledgerly/features/quotations/domain/entities/quotation_entity.dart';
import 'package:ledgerly/features/quotations/domain/repositories/quotation_repository.dart';

class QuotationRepositoryImpl implements QuotationRepository {
  final QuotationRemoteDatasource _datasource;

  QuotationRepositoryImpl(this._datasource);

  @override
  Future<QuotationEntity> createQuotation(QuotationEntity quotation) =>
      _datasource.createQuotation(quotation);

  @override
  Future<void> deleteQuotation(int id) => _datasource.deleteQuotation(id);

  @override
  Future<QuotationEntity> getQuotationById(int id) =>
      _datasource.getQuotationById(id);

  @override
  Future<List<QuotationEntity>> getQuotations() => _datasource.getQuotations();

  @override
  Future<List<QuotationEntity>> getQuotationsByClient(int clientId) =>
      _datasource.getQuotationsByClient(clientId);

  @override
  Future<void> updateQuotation(QuotationEntity quotation) =>
      _datasource.updateQuotation(quotation);
}
