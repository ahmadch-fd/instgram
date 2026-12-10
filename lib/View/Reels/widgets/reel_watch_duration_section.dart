import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Models/reel.dart';
import '../reel_viewer_screen.dart';
import 'reel_insights_section_heading.dart';
import 'reel_retention_chart.dart';

class ReelWatchDurationSection extends StatelessWidget {
  const ReelWatchDurationSection({super.key, required this.reel});

  final Reel reel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const ReelInsightsSectionHeading('How long people watched your reel'),
      SizedBox(height: 16.w),
      Center(
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          button: true,
          label: 'Play reel preview',
          child: SizedBox(
            key: const ValueKey('reel-watch-preview'),
            width: 100.w,
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Material(
                color: const Color(0xFFF2F3F6),
                borderRadius: BorderRadius.circular(8.r),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => ReelViewerScreen(reel: reel),
                    ),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        reel.thumbnailUrl,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                        frameBuilder: (context, image, frame, _) =>
                            frame == null
                            ? const ColoredBox(color: Color(0xFFF2F3F6))
                            : image,
                        errorBuilder: (_, _, _) =>
                            const ColoredBox(color: Color(0xFFF2F3F6)),
                      ),
                      const ColoredBox(color: Color(0x26000000)),
                      const Center(
                        child: CustomPaint(
                          size: Size.square(28),
                          painter: _PlayOutlinePainter(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      SizedBox(height: 16.w),
      const ReelRetentionChart(),
    ],
  );
}

class _PlayOutlinePainter extends CustomPainter {
  const _PlayOutlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.29, size.height * 0.13)
      ..lineTo(size.width * 0.29, size.height * 0.87)
      ..quadraticBezierTo(
        size.width * 0.29,
        size.height * 0.96,
        size.width * 0.38,
        size.height * 0.91,
      )
      ..lineTo(size.width * 0.87, size.height * 0.54)
      ..quadraticBezierTo(
        size.width * 0.97,
        size.height * 0.47,
        size.width * 0.87,
        size.height * 0.41,
      )
      ..lineTo(size.width * 0.38, size.height * 0.09)
      ..quadraticBezierTo(
        size.width * 0.29,
        size.height * 0.04,
        size.width * 0.29,
        size.height * 0.13,
      )
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_PlayOutlinePainter oldDelegate) => false;
}
