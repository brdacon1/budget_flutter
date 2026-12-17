import 'package:material_ui/material_ui.dart';
import 'package:oflite/modules/receipt/presenter/receipt_picker/strings/receipt_picker_pt_string.dart';
import 'package:oflite/shared/common/constants/colors.dart';

/// Cabeçalho do modal: alça, título e busca (igual ao de orçamentos).
class ReceiptPickerHeader extends StatelessWidget {
  const ReceiptPickerHeader({super.key, required this.onSearch});

  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: sheetHandleColor,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          ReceiptPickerStrings.title,
          style: const TextStyle(
            color: whiteColor,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          onChanged: onSearch,
          style: const TextStyle(color: whiteColor),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: ReceiptPickerStrings.searchHint,
            hintStyle: const TextStyle(color: mutedTextColor),
            prefixIcon: const Icon(Icons.search, color: mutedTextColor),
            filled: true,
            fillColor: secondaryColor,
            isDense: true,
            border: border(cardBorderColor),
            enabledBorder: border(cardBorderColor),
            focusedBorder: border(buttonColor),
          ),
        ),
      ],
    );
  }
}
