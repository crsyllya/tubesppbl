import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/ticket_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/ticket_model.dart';
import '../theme.dart';

class MyTicketsPage extends StatefulWidget {
  const MyTicketsPage({super.key});
  @override
  State<MyTicketsPage> createState() => _MyTicketsPageState();
}

class _MyTicketsPageState extends State<MyTicketsPage> {
  bool _showAll = true;
  final _fmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<UserProvider>().currentUser?.id;
      if (uid != null) context.read<TicketProvider>().loadMyTickets(uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov   = context.watch<TicketProvider>();
    final tickets = _showAll ? prov.myTickets : prov.upcomingTickets;

    return Scaffold(
      backgroundColor: AppColors.surfacePage,
      appBar: AppBar(
        title: const Text('My Tickets'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // Toggle
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(children: [
              _Toggle('All',      _showAll,  () => setState(() => _showAll = true)),
              const SizedBox(width: 8),
              _Toggle('Upcoming', !_showAll, () => setState(() => _showAll = false)),
            ]),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: prov.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primaryMain))
                : tickets.isEmpty
                    ? Center(
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.confirmation_number_outlined,
                              size: 56, color: AppColors.textMuted),
                          const SizedBox(height: 12),
                          Text('Belum ada tiket',
                              style: AppTextStyles.h4.copyWith(color: AppColors.textMuted)),
                          const SizedBox(height: 4),
                          Text('Beli tiket event favoritmu!', style: AppTextStyles.caption),
                        ]),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: tickets.length,
                        itemBuilder: (_, i) => _TicketCard(
                          ticket: tickets[i],
                          fmt: _fmt,
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _Toggle(this.label, this.active, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.primaryMain : AppColors.surfaceCard,
          borderRadius: AppRadius.pillBorderRadius,
          border: Border.all(
            color: active ? AppColors.primaryMain : AppColors.borderDefault),
        ),
        child: Text(label,
            style: AppTextStyles.labelLarge.copyWith(
                color: active ? Colors.white : AppColors.textBody)),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final TicketModel ticket;
  final NumberFormat fmt;
  const _TicketCard({required this.ticket, required this.fmt});

  @override
  Widget build(BuildContext context) {
    final isValid    = ticket.status == 'valid';
    final statusText = isValid ? 'Valid' : 'Used';
    final statusColor = isValid ? AppColors.successMain : AppColors.textMuted;
    final statusBg    = isValid ? AppColors.successTint : AppColors.surfacePage;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.primaryDeep,
        borderRadius: AppRadius.lgBorderRadius,
        boxShadow: AppShadows.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Thumbnail
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withOpacity(0.3),
              borderRadius: AppRadius.mdBorderRadius,
            ),
            child: const Icon(Icons.music_note, color: Colors.white60, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(ticket.eventTitle,
                      style: AppTextStyles.labelLarge.copyWith(color: Colors.white),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: AppRadius.pillBorderRadius,
                  ),
                  child: Text(statusText,
                      style: AppTextStyles.labelSmall.copyWith(color: statusColor)),
                ),
              ]),
              const SizedBox(height: 4),
              Text('${ticket.eventDate} · ${ticket.ticketType} · ${ticket.gate}',
                  style: AppTextStyles.caption.copyWith(color: Colors.white60)),
              const SizedBox(height: 8),
              Row(children: [
                Text('${ticket.quantity}x ${ticket.ticketType} · Row 3 · Seat 12',
                    style: AppTextStyles.caption.copyWith(color: Colors.white60)),
                const Spacer(),
                GestureDetector(
                  onTap: () {},
                  child: Row(children: [
                    Icon(Icons.download_outlined, size: 14, color: AppColors.primaryLight),
                    const SizedBox(width: 4),
                    Text('Ticket',
                        style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primaryLight)),
                  ]),
                ),
              ]),
              const SizedBox(height: 4),
              Text('Purchased · ${fmt.format(ticket.totalPrice)}',
                  style: AppTextStyles.caption.copyWith(color: Colors.white38)),
            ]),
          ),
        ]),
      ),
    );
  }
}