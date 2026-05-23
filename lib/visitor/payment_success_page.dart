import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/event_model.dart';
import '../../models/ticket_model.dart';
import '../theme.dart';
import 'ticket_detail_page.dart';

class PaymentSuccessPage extends StatelessWidget {
  final TicketModel ticket;
  final EventModel event;
  const PaymentSuccessPage({super.key, required this.ticket, required this.event});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.surfaceCard,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              // Success icon
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.successMain, width: 2.5),
                ),
                child: const Icon(Icons.check, color: AppColors.successMain, size: 36),
              ),
              const SizedBox(height: 20),
              Text('Payment Successful!', style: AppTextStyles.h2),
              const SizedBox(height: 6),
              Text('Ticket sent to', style: AppTextStyles.caption),
              Text('user@gmail.com',
                  style: AppTextStyles.body.copyWith(color: AppColors.primaryMain)),
              const SizedBox(height: 16),
              Text(fmt.format(ticket.totalPrice),
                  style: AppTextStyles.h1.copyWith(color: AppColors.primaryMain, fontSize: 30)),
              Text('Order #${ticket.orderCode}', style: AppTextStyles.caption),
              const SizedBox(height: 24),

              // Ticket summary card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryDeep,
                  borderRadius: AppRadius.lgBorderRadius,
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(event.title,
                      style: AppTextStyles.h4.copyWith(color: Colors.white),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text('${event.date} · ${event.venue}',
                      style: AppTextStyles.caption.copyWith(color: Colors.white60)),
                  const SizedBox(height: 12),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: _TicketInfo('Ticket', ticket.ticketType, Colors.white70, Colors.white)),
                    Expanded(child: _TicketInfo('Seat', 'Row 3 · 12', Colors.white70, Colors.white)),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: _TicketInfo('Gate', ticket.gate, Colors.white70, Colors.white)),
                    Expanded(child: _TicketInfo('Status', 'Valid', Colors.white70, AppColors.successMain)),
                  ]),
                ]),
              ),
              const Spacer(),

              FilledButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TicketDetailPage(ticket: ticket, event: event),
                  ),
                ),
                child: Text('View my ticket', style: AppTextStyles.buttonLarge),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () =>
                    Navigator.popUntil(context, (r) => r.isFirst),
                child: Text('Back to home',
                    style: AppTextStyles.button.copyWith(color: AppColors.primaryMain)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketInfo extends StatelessWidget {
  final String label, value;
  final Color labelColor, valueColor;
  const _TicketInfo(this.label, this.value, this.labelColor, this.valueColor);

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTextStyles.caption.copyWith(color: labelColor)),
      Text(value, style: AppTextStyles.labelLarge.copyWith(color: valueColor)),
    ]);
  }
}