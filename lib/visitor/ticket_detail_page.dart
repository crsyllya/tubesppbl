import 'package:flutter/material.dart';
import '../../models/event_model.dart';
import '../../models/ticket_model.dart';
import '../theme.dart';

class TicketDetailPage extends StatelessWidget {
  final TicketModel ticket;
  final EventModel event;
  const TicketDetailPage({super.key, required this.ticket, required this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfacePage,
      appBar: AppBar(
        title: const Text('My Ticket'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined),
            onPressed: () {},
            tooltip: 'Download',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // ── Ticket card ──
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: AppRadius.lgBorderRadius,
              boxShadow: AppShadows.elevated,
            ),
            child: Column(children: [
              // Header strip
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: AppColors.primaryDeep,
                  borderRadius: BorderRadius.vertical(top: AppRadius.lg),
                ),
                child: Column(children: [
                  Text('EventEast',
                      style: AppTextStyles.h4.copyWith(color: Colors.white60)),
                  const SizedBox(height: 4),
                  Text(event.title,
                      style: AppTextStyles.h3.copyWith(color: Colors.white),
                      textAlign: TextAlign.center,
                      maxLines: 2),
                  Text('${event.venue} · ${event.date}',
                      style: AppTextStyles.caption.copyWith(color: Colors.white60),
                      textAlign: TextAlign.center),
                ]),
              ),

              // Dashed separator
              _DashedDivider(),

              // QR code placeholder
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(children: [
                  Container(
                    width: 160, height: 160,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.borderDefault),
                      borderRadius: AppRadius.mdBorderRadius,
                    ),
                    child: CustomPaint(painter: _QrPainter()),
                  ),
                  const SizedBox(height: 12),
                  Text(ticket.orderCode,
                      style: AppTextStyles.caption.copyWith(fontFamily: 'monospace')),
                ]),
              ),

              // Ticket info grid
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(children: [
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: _TicketField('Ticket Type', ticket.ticketType)),
                    Expanded(child: _TicketField('Gate', ticket.gate)),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: _TicketField('Name', 'James Miller')),
                    Expanded(child: _TicketField('Seat', 'Row 3 · 12')),
                  ]),
                  const Divider(height: 24),
                  Row(children: [
                    Expanded(child: _TicketField('Time', '${event.startTime} WIB')),
                    Expanded(
                      child: _TicketField('Status', 'Valid',
                          valueColor: AppColors.successMain),
                    ),
                  ]),
                ]),
              ),
            ]),
          ),

          const SizedBox(height: 16),

          // Screenshot hint
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.warningTint,
              borderRadius: AppRadius.mdBorderRadius,
            ),
            child: Row(children: [
              Icon(Icons.info_outline, color: AppColors.warningText, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Show this QR at the entrance. Screenshot for offline access.',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.warningText),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _TicketField extends StatelessWidget {
  final String label, value;
  final Color? valueColor;
  const _TicketField(this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTextStyles.caption),
      const SizedBox(height: 2),
      Text(value,
          style: AppTextStyles.labelLarge
              .copyWith(color: valueColor ?? AppColors.textHeading)),
    ]);
  }
}

class _DashedDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 20, height: 20,
        decoration: const BoxDecoration(
          color: AppColors.surfacePage,
          shape: BoxShape.circle,
        ),
      ),
      Expanded(
        child: CustomPaint(
          painter: _DashedLinePainter(),
          child: const SizedBox(height: 1),
        ),
      ),
      Container(
        width: 20, height: 20,
        decoration: const BoxDecoration(
          color: AppColors.surfacePage,
          shape: BoxShape.circle,
        ),
      ),
    ]);
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.borderDefault
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + 6, 0), paint);
      x += 10;
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// Simple QR-like pattern (placeholder — replace with qr_flutter package)
class _QrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.textHeading;
    final cell = size.width / 21;

    // Corner squares
    void corner(double ox, double oy) {
      canvas.drawRect(Rect.fromLTWH(ox, oy, cell * 7, cell * 7), paint);
      canvas.drawRect(
        Rect.fromLTWH(ox + cell, oy + cell, cell * 5, cell * 5),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(Rect.fromLTWH(ox + cell * 2, oy + cell * 2, cell * 3, cell * 3), paint);
    }

    corner(0, 0);
    corner(size.width - cell * 7, 0);
    corner(0, size.height - cell * 7);

    // Random data dots
    final rng = [3,5,8,10,12,14,16,4,7,11,15,6,9,13];
    for (var i = 0; i < rng.length; i++) {
      for (var j = 0; j < rng.length; j++) {
        if ((rng[i] + rng[j]) % 3 == 0) {
          canvas.drawRect(
            Rect.fromLTWH(rng[i] * cell, rng[j] * cell, cell * 0.8, cell * 0.8),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_) => false;
}