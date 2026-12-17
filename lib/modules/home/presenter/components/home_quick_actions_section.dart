import 'package:material_ui/material_ui.dart';
import 'package:oflite/modules/home/presenter/components/home_section_header.dart';

/// Uma categoria de atalhos: título + grade própria de 4 colunas.
class HomeQuickActionsSection extends StatelessWidget {
  const HomeQuickActionsSection({
    super.key,
    required this.title,
    required this.items,
  });

  final String title;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HomeSectionHeader(title: title),
        for (var i = 0; i < items.length; i += 4) ...[
          if (i > 0) const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var j = i; j < i + 4; j++) ...[
                if (j > i) const SizedBox(width: 8),
                Expanded(
                  child: j < items.length ? items[j] : const SizedBox(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
