import 'package:flutter/widgets.dart';

/// Textos do modal de escolha de recibo.
class ReceiptPickerStrings {
  const ReceiptPickerStrings._();

  static bool get _isPt =>
      WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'pt';

  static String get title =>
      _isPt ? 'Selecione o recibo' : 'Select the receipt';
  static String get searchHint => _isPt ? 'Buscar recibo' : 'Search receipt';
  static String get empty =>
      _isPt ? 'Nenhum recibo neste orçamento.' : 'No receipts in this budget.';
  static String get loadError =>
      _isPt
          ? 'Não foi possível carregar os recibos.'
          : 'Could not load receipts.';
}
