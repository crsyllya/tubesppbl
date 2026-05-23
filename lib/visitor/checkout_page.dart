import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/event_model.dart';
import '../../models/ticket_model.dart';
import '../../providers/ticket_provider.dart';
import '../../providers/user_provider.dart';
import '../theme.dart';
import 'payment_success_page.dart';

class CheckoutPage extends StatefulWidget {
  final EventModel event;
  final TicketTypeModel ticketType;
  final int quantity;

  const CheckoutPage({
    super.key,
    required this.event,
    required this.ticketType,
    required this.quantity,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _fmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  int _step = 0; // 0=Order, 1=Payment, 2=Confirm
  String _paymentMethod = 'BCA Virtual Account';
  bool _loading = false;

  static const _methods = [
    ('BCA Virtual Account', 'Transfer · instant confirm'),
    ('QRIS', 'Gopay, OVO, Dana, ShopeePay'),
    ('Credit/Debit Card', 'Visa, Mastercard'),
  ];

  double get _subtotal => widget.ticketType.price * widget.quantity;
  double get _serviceFee => 15000;
  double get _tax => _subtotal * 0.11;
  double get _total => _subtotal + _serviceFee + _tax;

  Future<void> _pay() async {
    setState(() => _loading = true);
    final user  = context.read<UserProvider>().currentUser!;
    final ticket = await context.read<TicketProvider>().purchaseTicket(
      eventId:     widget.event.id!,
      userId:      user.id!,
      eventTitle:  widget.event.title,
      eventDate:   widget.event.date,
      eventVenue:  widget.event.venue,
      ticketType:  widget.ticketType.name,
      quantity:    widget.quantity,
      unitPrice:   widget.ticketType.price,
    );
    setState(() => _loading = false);
    if (!mounted || ticket == null) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => PaymentSuccessPage(ticket: ticket, event: widget.event)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceCard,
      appBar: AppBar(
        title: const Text('Checkout'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(46),
          child: _CheckoutStepper(step: _step),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ── Order summary ──
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppDecorations.card(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.event.title,
                  style: AppTextStyles.h4, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text('${widget.event.date} · ${widget.event.venue} · ${widget.quantity}x ${widget.ticketType.name}',
                  style: AppTextStyles.caption),
            ]),
          ),
          const SizedBox(height: 20),

          // ── Price breakdown ──
          _PriceRow('Ticket',       _fmt.format(_subtotal)),
          _PriceRow('Service Fee',  _fmt.format(_serviceFee)),
          _PriceRow('Tax (11%)',    _fmt.format(_tax)),
          const Divider(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Total', style: AppTextStyles.h4),
            Text(_fmt.format(_total),
                style: AppTextStyles.h3.copyWith(color: AppColors.primaryMain)),
          ]),
          const SizedBox(height: 24),

          // ── Payment method ──
          Text('Payment method', style: AppTextStyles.h4),
          const SizedBox(height: 12),
          ..._methods.map((m) {
            final sel = _paymentMethod == m.$1;
            return GestureDetector(
              onTap: () => setState(() => _paymentMethod = m.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: sel ? AppColors.primaryTint : AppColors.surfaceCard,
                  borderRadius: AppRadius.mdBorderRadius,
                  border: Border.all(
                    color: sel ? AppColors.primaryMain : AppColors.borderDefault,
                    width: sel ? 1.5 : 1,
                  ),
                ),
                child: Row(children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 20, height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: sel ? AppColors.primaryMain : AppColors.borderDefault,
                          width: 1.5),
                      color: sel ? AppColors.primaryMain : Colors.transparent,
                    ),
                    child: sel
                        ? const Icon(Icons.check, color: Colors.white, size: 12)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m.$1, style: AppTextStyles.labelLarge),
                    Text(m.$2, style: AppTextStyles.caption),
                  ]),
                ]),
              ),
            );
          }),
          const SizedBox(height: 100),
        ]),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _loading ? null : _pay,
            child: _loading
                ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text('Pay ${_fmt.format(_total)}', style: AppTextStyles.buttonLarge),
          ),
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label, value;
  const _PriceRow(this.label, this.value);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: AppTextStyles.body.copyWith(color: AppColors.textMuted)),
        Text(value, style: AppTextStyles.body),
      ]),
    );
  }
}

class _CheckoutStepper extends StatelessWidget {
  final int step;
  const _CheckoutStepper({required this.step});

  @override
  Widget build(BuildContext context) {
    final steps = ['Order', 'Payment', 'Confirm'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: steps.asMap().entries.map((e) {
          final active = e.key <= step;
          return Expanded(
            child: Row(children: [
              Expanded(child: Container(
                height: 3,
                decoration: BoxDecoration(
                  color: active ? AppColors.primaryMain : AppColors.borderDefault,
                  borderRadius: AppRadius.pillBorderRadius,
                ),
              )),
              const SizedBox(width: 6),
              Text(e.value,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: active ? AppColors.primaryMain : AppColors.textMuted,
                    fontWeight: e.key == step ? FontWeight.w700 : FontWeight.w400,
                  )),
              if (e.key < steps.length - 1) const SizedBox(width: 6),
            ]),
          );
        }).toList(),
      ),
    );
  }
}