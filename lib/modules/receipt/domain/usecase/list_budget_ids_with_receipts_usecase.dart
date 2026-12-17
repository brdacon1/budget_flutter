import 'package:oflite/modules/receipt/domain/entity/receipt_ledger.dart';
import 'package:oflite/modules/receipt/domain/repository/receipt_ledger_repository.dart';
import 'package:oflite/shared/design_pattern/result.dart';

/// Ids dos orçamentos que têm ao menos um recibo. Sempre lê de novo, para um
/// recibo recém-criado já aparecer.
class ListBudgetIdsWithReceiptsUsecase {
  final ReceiptLedgerRepository _ledger;

  const ListBudgetIdsWithReceiptsUsecase(this._ledger);

  Future<Result<Set<String>>> call() async {
    final result = await _ledger.fetchLedger(forceRefresh: true);
    return switch (result) {
      Ok<ReceiptLedger>(:final value) => Result.ok(value.byBudget.keys.toSet()),
      Error(:final error) => Result.error(error),
    };
  }
}
