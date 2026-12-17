import 'package:flutter_test/flutter_test.dart';
import 'package:oflite/modules/receipt/data/model/receipt.dart';
import 'package:oflite/modules/receipt/domain/usecase/filter_receipts_usecase.dart';

void main() {
  const filter = FilterReceiptsUsecase();
  const list = [
    Receipt(id: '111', descricao: 'Entrada'),
    Receipt(id: '222', descricao: 'Parcela final'),
  ];

  test('busca por descrição ou número; vazia devolve tudo', () {
    expect(filter(list, ''), list);
    expect(filter(list, ' PARC ').single.id, '222');
    expect(filter(list, '11').single.id, '111');
    expect(filter(list, 'nada'), isEmpty);
  });
}
