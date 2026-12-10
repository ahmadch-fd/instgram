import 'package:material_ui/material_ui.dart';

import '../../../Res/app_typography.dart';

class ReelInsightsSectionHeading extends StatelessWidget {
  const ReelInsightsSectionHeading(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.reelSummaryHeading;
    return Row(
      children: [
        Flexible(child: Text(title, style: style)),
        const SizedBox(width: 8),
        ClipRect(
          child: SizedBox.square(
            dimension: 18,
            child: OverflowBox(
              minWidth: 27,
              maxWidth: 27,
              minHeight: 27,
              maxHeight: 27,
              child: Image.asset(
                'assets/images/reels_screen/White Information Icon Circle.png',
                fit: BoxFit.contain,
                color: style.color,
                colorBlendMode: BlendMode.srcIn,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
