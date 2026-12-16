import 'package:oflite/modules/receipt/data/model/receipt.dart';

/// Busca de recibos pela descrição ou pelo número, sem diferenciar caixa.
class FilterReceiptsUsecase {
  const FilterReceiptsUsecase();

  List<Receipt> call(List<Receipt> receipts, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return receipts;
    return receipts
        .where(
          (r) =>
              (r.descricao ?? '').toLowerCase().contains(q) ||
              (r.id ?? '').contains(q),
        )
        .toList();
  }
}
