import 'package:flutter/material.dart';
import 'package:virtuoso_tuner/core/theme.dart';

class MockSheetMusic extends StatelessWidget {
  final int selectedVoiceIndex; // 0: Soprano, 1: Alto, 2: Tenor, 3: Bajo
  final double playbackProgress; // 0.0 to 1.0

  const MockSheetMusic({
    super.key,
    required this.selectedVoiceIndex,
    required this.playbackProgress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400,
      width: double.infinity,
      decoration: BoxDecoration(
        color: ObsidianTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: CustomPaint(
          painter: _SheetMusicPainter(
            selectedVoiceIndex: selectedVoiceIndex,
            playbackProgress: playbackProgress,
          ),
        ),
      ),
    );
  }
}

class _SheetMusicPainter extends CustomPainter {
  final int selectedVoiceIndex;
  final double playbackProgress;

  _SheetMusicPainter({
    required this.selectedVoiceIndex,
    required this.playbackProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double paddingX = 20.0;
    final double workableWidth = size.width - (paddingX * 2);

    final double staffSpacing = 90.0;
    final double firstStaffY = 50.0;
    final double lineSpacing = 6.0;

    final Paint staffPaint = Paint()
      ..color = ObsidianTheme.outline.withOpacity(0.3)
      ..strokeWidth = 1.0;

    final Paint highlightPaint = Paint()
      ..color = ObsidianTheme.primary.withOpacity(0.12)
      ..style = PaintingStyle.fill;

    final Paint highlightBorderPaint = Paint()
      ..color = ObsidianTheme.primary.withOpacity(0.4)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final Paint notePaint = Paint()
      ..color = ObsidianTheme.textOnSurface
      ..style = PaintingStyle.fill;

    final Paint stemPaint = Paint()
      ..color = ObsidianTheme.textOnSurface
      ..strokeWidth = 1.5;

    // Draw the 4 SATB staves
    for (int staffIdx = 0; staffIdx < 4; staffIdx++) {
      final double staffY = firstStaffY + (staffIdx * staffSpacing);

      // Highlight the active voice staff line
      if (staffIdx == selectedVoiceIndex) {
        final rect = Rect.fromLTWH(
          paddingX - 10,
          staffY - 12,
          workableWidth + 20,
          (lineSpacing * 4) + 24,
        );
        canvas.drawRect(rect, highlightPaint);
        canvas.drawRect(rect, highlightBorderPaint);
      }

      // Draw the 5 lines of the staff
      for (int line = 0; line < 5; line++) {
        final double y = staffY + (line * lineSpacing);
        canvas.drawLine(
          Offset(paddingX, y),
          Offset(size.width - paddingX, y),
          staffPaint,
        );
      }

      // Draw G-Clef and F-Clef markers (stylized lines)
      final bool isTreble = staffIdx < 2; // Soprano/Alto use Treble, Tenor/Bass use Bass
      _drawStylizedClef(canvas, paddingX + 10, staffY, lineSpacing, isTreble);

      // Draw notes along the staff
      _drawMockNotesForStaff(canvas, paddingX + 50, staffY, lineSpacing, workableWidth - 60, staffIdx);
    }

    // Draw active vertical playhead pointer
    final double playheadX = paddingX + 50 + (playbackProgress * (workableWidth - 70));
    final Paint playheadPaint = Paint()
      ..color = ObsidianTheme.success
      ..strokeWidth = 2.0;

    canvas.drawLine(
      Offset(playheadX, firstStaffY - 20),
      Offset(playheadX, firstStaffY + (3 * staffSpacing) + (lineSpacing * 4) + 20),
      playheadPaint,
    );

    // Playhead glowing circles on ends
    canvas.drawCircle(Offset(playheadX, firstStaffY - 20), 4.0, Paint()..color = ObsidianTheme.success);
    canvas.drawCircle(
      Offset(playheadX, firstStaffY + (3 * staffSpacing) + (lineSpacing * 4) + 20),
      4.0,
      Paint()..color = ObsidianTheme.success,
    );
  }

  void _drawStylizedClef(Canvas canvas, double x, double y, double spacing, bool isTreble) {
    final paint = Paint()
      ..color = ObsidianTheme.primary
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    if (isTreble) {
      // stylized treble clef
      final path = Path()
        ..moveTo(x, y + (spacing * 4.5))
        ..lineTo(x, y - (spacing * 1))
        ..quadraticBezierTo(x + 10, y - spacing, x + 5, y + spacing)
        ..quadraticBezierTo(x - 5, y + (spacing * 3), x + 8, y + (spacing * 3.5));
      canvas.drawPath(path, paint);
    } else {
      // stylized bass clef
      final path = Path()
        ..moveTo(x - 2, y + spacing)
        ..arcToPoint(
          Offset(x + 8, y + (spacing * 2)),
          radius: const Radius.circular(6.0),
          clockwise: true,
        );
      canvas.drawPath(path, paint);
      // bass dots
      canvas.drawCircle(Offset(x + 12, y + spacing), 1.5, Paint()..color = ObsidianTheme.primary);
      canvas.drawCircle(Offset(x + 12, y + (spacing * 2)), 1.5, Paint()..color = ObsidianTheme.primary);
    }
  }

  void _drawMockNotesForStaff(
    Canvas canvas,
    double startX,
    double staffY,
    double lineSpacing,
    final double totalWidth,
    int voiceIndex,
  ) {
    // Generate deterministic pitches based on voice index
    final List<int> notePitches = voiceIndex == 0
        ? [0, 2, 4, 3, 5, 4, 7, 6] // Soprano: higher notes
        : voiceIndex == 1
            ? [2, 0, 1, 2, 2, 0, 3, 2] // Alto
            : voiceIndex == 2
                ? [4, 3, 2, 0, 3, 2, 1, 0] // Tenor
                : [6, 5, 3, 4, 2, 3, 0, 0]; // Bajo: lower notes

    final double noteStepX = totalWidth / notePitches.length;

    final notePaint = Paint()
      ..color = ObsidianTheme.textOnSurface
      ..style = PaintingStyle.fill;

    final stemPaint = Paint()
      ..color = ObsidianTheme.textOnSurface
      ..strokeWidth = 1.5;

    for (int i = 0; i < notePitches.length; i++) {
      final double noteX = startX + (i * noteStepX) + 15;
      // Map note pitches to Y relative offset. Higher pitch = lower relative Y
      final double noteY = staffY + (4 * lineSpacing) - (notePitches[i] * (lineSpacing / 2));

      // Draw oval note head
      canvas.drawOval(
        Rect.fromCenter(center: Offset(noteX, noteY), width: 10, height: 7),
        notePaint,
      );

      // Draw note stem (vertical line up or down)
      final bool stemUp = notePitches[i] < 4;
      final double stemYEnd = stemUp ? noteY - 24 : noteY + 24;
      canvas.drawLine(
        Offset(noteX + 4.5, noteY),
        Offset(noteX + 4.5, stemYEnd),
        stemPaint,
      );

      // Draw flags for 8th notes (every other note)
      if (i % 2 == 1) {
        canvas.drawLine(
          Offset(noteX + 4.5, stemYEnd),
          Offset(noteX + 10, stemYEnd + (stemUp ? 6 : -6)),
          stemPaint,
        );
      }

      // Draw ledger lines if notes are outside the staff
      if (notePitches[i] < -1) {
        // lower ledger lines
        canvas.drawLine(
          Offset(noteX - 8, staffY + (lineSpacing * 5)),
          Offset(noteX + 8, staffY + (lineSpacing * 5)),
          Paint()..color = ObsidianTheme.outline.withOpacity(0.5)..strokeWidth = 1.0,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
