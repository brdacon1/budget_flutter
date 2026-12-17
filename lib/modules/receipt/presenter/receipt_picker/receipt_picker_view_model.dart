import 'package:material_ui/material_ui.dart';
import 'package:oflite/modules/core/convert_coin/domain/repository/convert_coin_repository.dart';
import 'package:oflite/modules/receipt/data/model/receipt.dart';
import 'package:oflite/modules/receipt/domain/usecase/filter_receipts_usecase.dart';
import 'package:oflite/modules/receipt/domain/usecase/list_receipts_by_budget_usecase.dart';
import 'package:oflite/shared/design_pattern/result.dart';

/// Recibos de um orçamento, com busca, para o modal de compartilhar.
class ReceiptPickerViewModel extends ChangeNotifier {
  final ListReceiptsByBudgetUsecase _list;
  final ConvertCoinRepository _coin;
  final FilterReceiptsUsecase _filter;

  ReceiptPickerViewModel(
    this._list,
    this._coin, [
    this._filter = const FilterReceiptsUsecase(),
  ]);

  List<Receipt> _all = const [];
  String _query = '';
  bool _disposed = false;

  bool isLoading = true;
  bool hasError = false;

  List<Receipt> get receipts => _filter(_all, _query);

  Future<void> load(String budgetId) async {
    final result = await _list(budgetId);
    if (_disposed) return;
    switch (result) {
      case Ok(:final value):
        _all = [for (final item in value) item.receipt];
      case Error():
        hasError = true;
    }
    isLoading = false;
    notifyListeners();
  }

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  String formatValue(Receipt r) => _coin.convertFromDouble(r.valorTotal ?? 0);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
