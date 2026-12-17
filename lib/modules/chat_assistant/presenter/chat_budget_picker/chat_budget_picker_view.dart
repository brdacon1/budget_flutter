import 'package:oflite/modules/chat_assistant/presenter/chat_budget_picker/strings/chat_budget_picker_pt_string.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oflite/shared/common/widgets/adaptive/show_app_modal.dart';
import 'package:oflite/injection.dart';
import 'package:oflite/modules/chat_assistant/presenter/chat_budget_picker/chat_budget_picker_view_model.dart';
import 'package:oflite/modules/chat_assistant/presenter/chat_budget_picker/components/chat_budget_picker_header.dart';
import 'package:oflite/modules/chat_assistant/presenter/chat_budget_picker/components/chat_budget_picker_tile.dart';
import 'package:oflite/modules/dashboard/presenter/components/dashboard_month_filter.dart';
import 'package:oflite/shared/common/constants/colors.dart';

/// Modal (bottom sheet) para escolher um orçamento no chat.
///
/// Ocupa sempre 83% da tela, com ou sem teclado aberto. Fecha devolvendo o
/// id do orçamento tocado, ou `null` se o usuário sair sem escolher.
class ChatBudgetPickerView extends StatefulWidget {
  const ChatBudgetPickerView({
    super.key,
    this.initialQuery = '',
    this.onlyWithReceipts = false,
  });

  /// Mostra só os orçamentos que têm recibo (compartilhar recibo).
  final bool onlyWithReceipts;

  /// Busca inicial (ex.: nome do cliente digitado no chat).
  final String initialQuery;

  static Future<String?> show(
    BuildContext context, {
    String initialQuery = '',
    bool onlyWithReceipts = false,
  }) {
    return showAppModal<String>(
      context,
      builder:
          (_) => ChatBudgetPickerView(
            initialQuery: initialQuery,
            onlyWithReceipts: onlyWithReceipts,
          ),
    );
  }

  @override
  State<ChatBudgetPickerView> createState() => _ChatBudgetPickerViewState();
}

class _ChatBudgetPickerViewState extends State<ChatBudgetPickerView> {
  final _vm = getIt<ChatBudgetPickerViewModel>();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _vm.init(widget.initialQuery, widget.onlyWithReceipts);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _vm.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 200) _vm.loadMore();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Container(
      height: media.size.height * 0.83,
      decoration: const BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: ListenableBuilder(
        listenable: _vm,
        builder:
            (context, _) => Column(
              children: [
                ChatBudgetPickerHeader(
                  initialQuery: widget.initialQuery,
                  status: _vm.status,
                  onSearch: _vm.search,
                  onStatus: _vm.selectStatus,
                ),
                const SizedBox(height: 10),
                DashboardMonthFilter(
                  month: _vm.month,
                  canGoNext: _vm.canGoNextMonth,
                  onPrevious: _vm.previousMonth,
                  onNext: _vm.nextMonth,
                ),
                const SizedBox(height: 12),
                // O teclado encolhe só a lista; a altura do modal não muda.
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
                    child: _buildList(),
                  ),
                ),
              ],
            ),
      ),
    );
  }

  Widget _buildList() {
    if (_vm.isLoading && _vm.budgets.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: loadingIndicatorColor),
      );
    }
    if (_vm.budgets.isEmpty) {
      return Center(
        child: Text(
          _vm.hasError
              ? ChatBudgetPickerStrings.loadError
              : _vm.onlyWithReceipts
              ? ChatBudgetPickerStrings.emptyWithReceipts
              : ChatBudgetPickerStrings.empty,
          textAlign: TextAlign.center,
          style: const TextStyle(color: mutedTextColor),
        ),
      );
    }
    // Lista curta demais para rolar (ex.: poucos do status na 1ª página):
    // sem rolagem não há gatilho, então pede a próxima página direto.
    if (_vm.hasMore && !_vm.isLoadingMore) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            _scroll.hasClients &&
            _scroll.position.maxScrollExtent <= 0) {
          _vm.loadMore();
        }
      });
    }
    final extra = _vm.isLoadingMore ? 1 : 0;
    return ListView.separated(
      controller: _scroll,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: _vm.budgets.length + extra,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        if (i >= _vm.budgets.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: CircularProgressIndicator(color: loadingIndicatorColor),
            ),
          );
        }
        final b = _vm.budgets[i];
        return ChatBudgetPickerTile(
          name: b.customerName ?? '',
          date: b.data ?? '',
          status: b.status ?? '',
          value: _vm.formatValue(b),
          onTap: () => Navigator.of(context).pop(b.id),
        );
      },
    );
  }
}
