import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/account_entity.dart';
import '../../domain/entities/account_transaction_entity.dart';

class AccountLedgerRemoteDatasource {
  final SupabaseClient _client;

  AccountLedgerRemoteDatasource(this._client);

  Future<List<AccountEntity>> getAllAccounts() async {
    // Accounts.current_balance is maintained automatically by trg_sync_account_balance
    final accountsResponse = await _client
        .from('accounts')
        .select()
        .eq('is_active', true)
        .order('id', ascending: true);

    return (accountsResponse as List)
        .map((row) => AccountEntity.fromJson(_normalizeAccountRow(row)))
        .toList();
  }

  Future<AccountEntity> getAccountById(int accountId) async {
    final row = await _client
        .from('accounts')
        .select()
        .eq('id', accountId)
        .single();

    return AccountEntity.fromJson(_normalizeAccountRow(row));
  }

  Future<List<AccountTransactionEntity>> getAccountTransactions(
    int accountId,
  ) async {
    final response = await _client
        .from('account_transactions')
        .select()
        .eq('account_id', accountId)
        .order('transaction_date', ascending: true)
        .order('id', ascending: true); // Deterministic tie-breaker for running balance

    List<AccountTransactionEntity> transactions = [];
    double runningBalance = 0.0;

    for (var row in response) {
      final normalized = _normalizeTransactionRow(row);
      final amount = normalized['amount'] as double;
      if (normalized['transactionType'] == 'credit') {
        runningBalance += amount;
      } else {
        runningBalance -= amount;
      }
      normalized['runningBalance'] = runningBalance;
      transactions.add(AccountTransactionEntity.fromJson(normalized));
    }

    // Usually we want to show the newest first in the UI
    return transactions.reversed.toList();
  }

  Future<AccountEntity> createAccount(
    AccountEntity account, {
    double? initialBalance,
    DateTime? initialBalanceDate,
  }) async {
    final payload = account.toJson()
      ..remove('id')
      ..remove('current_balance')
      ..remove('created_at')
      ..remove('updated_at');

    final response = await _client
        .from('accounts')
        .insert(payload)
        .select()
        .single();

    final created = AccountEntity.fromJson(_normalizeAccountRow(response));

    if (initialBalance != null && initialBalance > 0) {
      await setOpeningBalance(
        accountId: created.id,
        amount: initialBalance,
        date: initialBalanceDate,
        description: 'Opening balance equity / Starting balance',
      );
      return getAccountById(created.id);
    }

    return created;
  }

  /// Sets or updates the opening balance for an account.
  /// If an 'opening_balance' transaction already exists for this account, it updates it.
  /// Otherwise, it inserts a new credit transaction with reference_type 'opening_balance'.
  Future<void> setOpeningBalance({
    required int accountId,
    required double amount,
    DateTime? date,
    String? description,
  }) async {
    try {
      final existing = await _client
          .from('account_transactions')
          .select('id')
          .eq('account_id', accountId)
          .inFilter('reference_type', ['opening_balance', 'initial_balance'])
          .limit(1);

      final txDate = (date ?? DateTime.now()).toIso8601String();
      final txDesc = description?.trim().isNotEmpty == true
          ? description!.trim()
          : 'Initial / Starting balance';

      if (existing.isNotEmpty) {
        final existingId = existing.first['id'];
        await _client.from('account_transactions').update({
          'amount': amount,
          'transaction_type': 'credit',
          'description': txDesc,
          'transaction_date': txDate,
        }).eq('id', existingId);
      } else {
        await _client.from('account_transactions').insert({
          'account_id': accountId,
          'amount': amount,
          'transaction_type': 'credit',
          'reference_type': 'opening_balance',
          'description': txDesc,
          'transaction_date': txDate,
        });
      }
    } catch (e) {
      throw Exception('Failed to set opening balance: $e');
    }
  }

  /// Records a personal withdrawal (drawings) from an account.
  /// Inserts a debit transaction with reference_type 'withdrawal' (fallback to 'disbursement' if DB check constraint does not include 'withdrawal').
  Future<void> recordWithdrawal({
    required int accountId,
    required double amount,
    required String description,
    DateTime? date,
  }) async {
    try {
      final txDate = (date ?? DateTime.now()).toIso8601String();
      final txDesc = description.trim().isNotEmpty
          ? 'Personal withdrawal: ${description.trim()}'
          : 'Personal withdrawal for personal use';

      try {
        await _client.from('account_transactions').insert({
          'account_id': accountId,
          'amount': amount,
          'transaction_type': 'debit',
          'reference_type': 'withdrawal',
          'description': txDesc,
          'transaction_date': txDate,
        });
      } catch (insertError) {
        // Fallback to 'disbursement' if 'withdrawal' violates check constraint
        final errStr = insertError.toString().toLowerCase();
        if (errStr.contains('check') || errStr.contains('reference_type')) {
          await _client.from('account_transactions').insert({
            'account_id': accountId,
            'amount': amount,
            'transaction_type': 'debit',
            'reference_type': 'disbursement',
            'description': txDesc,
            'transaction_date': txDate,
          });
        } else {
          rethrow;
        }
      }
    } catch (e) {
      throw Exception('Failed to record withdrawal: $e');
    }
  }

  Map<String, dynamic> _normalizeAccountRow(Map<String, dynamic> row) {
    return {
      ...row,
      'current_balance': row['current_balance'] ?? row['currentBalance'] ?? 0.0,
    };
  }

  Map<String, dynamic> _normalizeTransactionRow(Map<String, dynamic> row) {
    return {
      'id': row['id'] ?? 0,
      'accountId': row['account_id'] ?? 0,
      'amount': (row['amount'] as num?)?.toDouble() ?? 0.0,
      'transactionType': row['transaction_type']?.toString() ?? '',
      'referenceType': row['reference_type']?.toString() ?? '',
      'referenceId': row['reference_id'],
      'description': row['description']?.toString(),
      'transactionDate':
          row['transaction_date']?.toString() ??
          DateTime.now().toIso8601String(),
      'isReconciled': row['is_reconciled'] ?? false,
      'reconciledAt': row['reconciled_at']?.toString(),
      'externalReference': row['external_reference']?.toString(),
      'transferId': row['transfer_id'],
      'createdAt': row['created_at']?.toString(),
    };
  }

  Future<int?> getAccountIdByReference(
    String referenceType,
    int referenceId,
  ) async {
    final response = await _client
        .from('account_transactions')
        .select('account_id')
        .eq('reference_type', referenceType)
        .eq('reference_id', referenceId)
        .limit(1);

    if (response.isEmpty) return null;
    return response.first['account_id'] as int?;
  }

  /// Transfer money between two accounts
  /// Creates a debit transaction in [fromAccountId] and a credit in [toAccountId]
  /// Both transactions are linked via [transfer_id]
  Future<void> transferBetweenAccounts({
    required int fromAccountId,
    required int toAccountId,
    required double amount,
    required String description,
    DateTime? date,
  }) async {
    try {
      await _client.rpc(
        'transfer_between_accounts',
        params: {
          'p_from_account_id': fromAccountId,
          'p_to_account_id': toAccountId,
          'p_amount': amount,
          'p_description': description,
          'p_date': (date ?? DateTime.now()).toIso8601String(),
        },
      );
    } catch (e) {
      throw Exception('Failed to transfer between accounts: $e');
    }
  }

  Future<Map<String, dynamic>> getTransferDetails(int transferId) async {
    try {
      final response = await _client
          .from('account_transfers')
          .select()
          .eq('id', transferId)
          .single();
      return response;
    } catch (e) {
      throw Exception('Failed to fetch transfer details: $e');
    }
  }

  Future<void> updateTransfer({
    required int transferId,
    required int fromAccountId,
    required int toAccountId,
    required double amount,
    required String description,
    required DateTime date,
  }) async {
    try {
      await _client.rpc(
        'update_transfer',
        params: {
          'p_transfer_id': transferId,
          'p_from_account_id': fromAccountId,
          'p_to_account_id': toAccountId,
          'p_amount': amount,
          'p_description': description,
          'p_date': date.toIso8601String(),
        },
      );
    } catch (e) {
      throw Exception('Failed to update transfer: $e');
    }
  }
}
