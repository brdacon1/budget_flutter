import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oflite/modules/home/presenter/components/home_quick_action_item.dart';
import 'package:oflite/modules/home/presenter/components/home_quick_actions.dart';
import 'package:oflite/modules/home/presenter/strings/home_pt_string.dart';

void main() {
  testWidgets('atalhos por categoria, na ordem pedida', (tester) async {
    void noop() {}
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: HomeQuickActions(
              createBudgetIcon: Icons.add,
              budgetListIcon: Icons.list,
              reportsIcon: Icons.bar_chart,
              registerItemsIcon: Icons.sell,
              onCreateBudget: noop,
              onShareBudgets: noop,
              onShareReceipt: noop,
              onOpenBudgets: noop,
              onOpenReports: noop,
              onRegisterItems: noop,
              onCreateReceipt: noop,
              onOpenReceipts: noop,
              onSaveProofs: noop,
              onConfigurePdf: noop,
              onPdfType: noop,
              onClientBudgets: noop,
              onSaveComments: noop,
            ),
          ),
        ),
      ),
    );

    final labels =
        tester
            .widgetList<HomeQuickActionItem>(find.byType(HomeQuickActionItem))
            .map((w) => w.label)
            .toList();
    expect(labels, [
      HomeStrings.createBudgets,
      HomeStrings.shareBudgets,
      HomeStrings.budgetList,
      HomeStrings.clientBudgets,
      HomeStrings.receiptList,
      HomeStrings.saveProofs,
      HomeStrings.createReceipts,
      HomeStrings.shareReceipt,
      HomeStrings.registerItems,
      HomeStrings.saveComments,
      HomeStrings.configurePdf,
      HomeStrings.reports,
      HomeStrings.pdfType,
    ]);
    expect(find.text(HomeStrings.receiptsSection), findsOneWidget);
  });
}
