import 'package:flutter_test/flutter_test.dart';
import 'package:oflite/modules/budget/data/model/customer_info_model.dart';
import 'package:oflite/modules/budget/domain/entity/budget_filter.dart';
import 'package:oflite/modules/budget/domain/entity/budget_page.dart';
import 'package:oflite/modules/budget/domain/usecase/list_budgets_page_usecase.dart';
import 'package:oflite/modules/chat_assistant/presenter/chat_budget_picker/chat_budget_picker_view_model.dart';
import 'package:oflite/modules/core/convert_coin/domain/repository/convert_coin_repository.dart';
import 'package:oflite/modules/receipt/domain/usecase/list_budget_ids_with_receipts_usecase.dart';
import 'package:oflite/shared/design_pattern/result.dart';

class _Page implements ListBudgetsPageUsecase {
  @override
  Future<Result<BudgetPage>> call(
    BudgetFilter filter, {
    String? cursor,
  }) async => Result.ok(
    BudgetPage(
      items: [CustomerInfo()..id = '1', CustomerInfo()..id = '2'],
      cursor: null,
      hasMore: false,
    ),
  );

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Ids implements ListBudgetIdsWithReceiptsUsecase {
  _Ids(this.result);

  final Result<Set<String>> result;

  @override
  Future<Result<Set<String>>> call() async => result;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Coin implements ConvertCoinRepository {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  ChatBudgetPickerViewModel build(Result<Set<String>> ids) =>
      ChatBudgetPickerViewModel(_Page(), _Coin(), _Ids(ids));

  test('só com recibos mostra apenas os orçamentos com recibo', () async {
    final vm = build(const Result.ok({'2'}));
    await vm.init('', true);
    expect(vm.budgets.map((b) => b.id), ['2']);
  });

  test('sem o filtro mostra todos', () async {
    final vm = build(const Result.ok({}));
    await vm.init();
    expect(vm.budgets.length, 2);
  });

  test('falha ao ler recibos: lista vazia com erro', () async {
    final vm = build(Result.error(Exception('x')));
    await vm.init('', true);
    expect(vm.budgets, isEmpty);
    expect(vm.hasError, isTrue);
  });
}
