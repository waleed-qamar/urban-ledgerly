import '../entities/quotation_entity.dart';

abstract class QuotationRepository {
  Future<List<QuotationEntity>> getQuotations();
  Future<List<QuotationEntity>> getQuotationsByClient(int clientId);
  Future<QuotationEntity> getQuotationById(int id);
  Future<QuotationEntity> createQuotation(QuotationEntity quotation);
  Future<void> updateQuotation(QuotationEntity quotation);
  Future<void> deleteQuotation(int id);
}
