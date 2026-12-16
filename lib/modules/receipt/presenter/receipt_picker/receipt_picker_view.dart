import 'package:material_ui/material_ui.dart';
import 'package:oflite/injection.dart';
import 'package:oflite/modules/receipt/data/model/receipt.dart';
import 'package:oflite/modules/receipt/presenter/receipt_picker/components/receipt_picker_header.dart';
import 'package:oflite/modules/receipt/presenter/receipt_picker/components/receipt_picker_tile.dart';
import 'package:oflite/modules/receipt/presenter/receipt_picker/receipt_picker_view_model.dart';
import 'package:oflite/modules/receipt/presenter/receipt_picker/strings/receipt_picker_pt_string.dart';
import 'package:oflite/shared/common/constants/colors.dart';
import 'package:oflite/shared/common/widgets/adaptive/show_app_modal.dart';

/// Modal para escolher um recibo do orçamento. Mesmo formato do modal de
/// orçamentos (83% da tela); devolve o recibo tocado, ou `null`.
class ReceiptPickerView extends StatefulWidget {
  const ReceiptPickerView({super.key, required this.budgetId});

  final String budgetId;

  static Future<Receipt?> show(
    BuildContext context, {
    required String budgetId,
  }) {
    return showAppModal<Receipt>(
      context,
      builder: (_) => ReceiptPickerView(budgetId: budgetId),
    );
  }

  @override
  State<ReceiptPickerView> createState() => _ReceiptPickerViewState();
}

class _ReceiptPickerViewState extends State<ReceiptPickerView> {
  final _vm = getIt<ReceiptPickerViewModel>();

  @override
  void initState() {
    super.initState();
    _vm.load(widget.budgetId);
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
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
      child: Column(
        children: [
          ReceiptPickerHeader(onSearch: _vm.search),
          const SizedBox(height: 12),
          // O teclado encolhe só a lista; a altura do modal não muda.
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
              child: ListenableBuilder(
                listenable: _vm,
                builder: (context, _) => _buildList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_vm.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: loadingIndicatorColor),
      );
    }
    final receipts = _vm.receipts;
    if (receipts.isEmpty) {
      return Center(
        child: Text(
          _vm.hasError
              ? ReceiptPickerStrings.loadError
              : ReceiptPickerStrings.empty,
          style: const TextStyle(color: mutedTextColor),
        ),
      );
    }
    return ListView.separated(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: receipts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final r = receipts[i];
        return ReceiptPickerTile(
          description: r.descricao ?? '',
          date: r.data ?? '',
          value: _vm.formatValue(r),
          onTap: () => Navigator.of(context).pop(r),
        );
      },
    );
  }
}
