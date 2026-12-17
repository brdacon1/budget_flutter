import 'package:material_ui/material_ui.dart';
import 'package:oflite/shared/common/constants/colors.dart';

/// Botão "Pronto" abaixo da barra de totais (tela aberta fora da tab, ex.:
/// pelo chat): fecha a tela e devolve o usuário ao fluxo de origem.
class BudgetListItemsDoneBar extends StatelessWidget {
  const BudgetListItemsDoneBar({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: secondaryColor,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton(
            onPressed: onDone,
            style: FilledButton.styleFrom(
              backgroundColor: buttonColor,
              foregroundColor: blackColor,
              shape: const StadiumBorder(),
            ),
            child: const Text(
              'Pronto',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
        ),
      ),
    );
  }
}
