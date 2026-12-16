import 'package:material_ui/material_ui.dart';
import 'package:oflite/shared/common/constants/colors.dart';

/// Título sutil de categoria seguido de uma linha fina até a borda.
class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(color: mutedTextColor, fontSize: 11),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Divider(height: 1, thickness: 0.5, color: mutedTextColor),
          ),
        ],
      ),
    );
  }
}
