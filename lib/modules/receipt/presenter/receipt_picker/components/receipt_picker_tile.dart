import 'package:material_ui/material_ui.dart';
import 'package:oflite/shared/common/constants/colors.dart';

/// Recibo do modal, no mesmo card dos orçamentos.
class ReceiptPickerTile extends StatelessWidget {
  const ReceiptPickerTile({
    super.key,
    required this.description,
    required this.date,
    required this.value,
    required this.onTap,
  });

  final String description;
  final String date;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: secondaryColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: cardBorderColor),
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(
          description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: whiteColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          date,
          style: const TextStyle(color: mutedTextColor, fontSize: 12),
        ),
        trailing: Text(
          value,
          style: const TextStyle(
            color: whiteColor,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
