import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/event_model.dart';
import '../../models/ticket_model.dart';
import '../../providers/event_provider.dart';
import '../theme.dart';
import 'checkout_page.dart';

class EventDetailPage extends StatefulWidget {
  final EventModel event;
  const EventDetailPage({super.key, required this.event});
  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  final _fmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  Map<int, int> _qty = {}; // ticketTypeId → qty
  List<TicketTypeModel> _types = [];
  bool _loadingTypes = true;

  @override
  void initState() {
    super.initState();
    _loadTypes();
  }

  Future<void> _loadTypes() async {
    await context.read<EventProvider>().loadTicketTypes(widget.event.id!);
    setState(() {
      _types = context.read<EventProvider>().ticketTypes;
      for (final t in _types) _qty[t.id!] = 0;
      _loadingTypes = false;
    });
  }

  double get _total {
    double sum = 0;
    for (final t in _types) {
      sum += t.price * (_qty[t.id!] ?? 0);
    }
    return sum;
  }

  TicketTypeModel? get _selectedType {
    for (final t in _types) {
      if ((_qty[t.id!] ?? 0) > 0) return t;
    }
    return null;
  }

  int get _totalQty =>
      _qty.values.fold(0, (a, b) => a + b);

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    return Scaffold(
      backgroundColor: AppColors.surfaceCard,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // ── Hero ──
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: AppColors.primaryDeep,
                leading: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: Colors.black26, shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                          color: Colors.black26, shape: BoxShape.circle),
                      child: const Icon(Icons.favorite_border,
                          color: Colors.white, size: 20),
                    ),
                    onPressed: () {},
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: AppDecorations.heroBanner,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 80, 16, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: AppRadius.pillBorderRadius,
                            ),
                            child: Text(e.genre.toUpperCase(),
                                style: AppTextStyles.labelSmall.copyWith(color: Colors.white)),
                          ),
                          const SizedBox(height: 6),
                          Text(e.title,
                              style: AppTextStyles.h2.copyWith(color: Colors.white)),
                          Text('${e.organizerName}',
                              style: AppTextStyles.caption.copyWith(color: Colors.white70)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Info rows ──
                      _InfoTile(Icons.calendar_today_outlined,
                          '${e.date}', '${e.startTime} – ${e.endTime} WIB'),
                      const Divider(height: 24),
                      _InfoTile(Icons.location_on_outlined,
                          e.venue, e.address),
                      const Divider(height: 24),
                      _InfoTile(Icons.people_outline,
                          '${e.capacity} capacity · Outdoor',
                          'Amphitheater · All ages'),
                      const Divider(height: 24),
                      Text(e.description, style: AppTextStyles.body),
                      const SizedBox(height: 24),

                      // ── Ticket selector ──
                      Text('Select tickets', style: AppTextStyles.h4),
                      const SizedBox(height: 12),

                      if (_loadingTypes)
                        const Center(child: CircularProgressIndicator(
                            color: AppColors.primaryMain))
                      else if (_types.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: AppDecorations.card(),
                          child: Text('Belum ada jenis tiket',
                              style: AppTextStyles.caption),
                        )
                      else
                        ..._types.map((t) => _TicketSelector(
                              type: t,
                              qty: _qty[t.id!] ?? 0,
                              fmt: _fmt,
                              onChanged: (v) =>
                                  setState(() => _qty[t.id!] = v),
                            )),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── Bottom bar ──
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 14, 20,
                  MediaQuery.of(context).padding.bottom + 14),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                border: const Border(
                    top: BorderSide(color: AppColors.borderDefault, width: 0.5)),
                boxShadow: AppShadows.elevated,
              ),
              child: Row(children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    _total > 0 ? _fmt.format(_total) : 'Pilih tiket',
                    style: AppTextStyles.h3.copyWith(color: AppColors.primaryMain),
                  ),
                  if (_totalQty > 0)
                    Text('$_totalQty tiket · ${_selectedType?.name ?? ""}',
                        style: AppTextStyles.caption),
                ]),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(140, 48),
                    backgroundColor: _totalQty > 0
                        ? AppColors.primaryMain
                        : AppColors.borderDefault,
                    foregroundColor: _totalQty > 0 ? Colors.white : AppColors.textMuted,
                  ),
                  onPressed: _totalQty > 0 && _selectedType != null
                      ? () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CheckoutPage(
                                event: e,
                                ticketType: _selectedType!,
                                quantity: _qty[_selectedType!.id!] ?? 1,
                              ),
                            ),
                          )
                      : null,
                  child: Text('Buy Ticket', style: AppTextStyles.button),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title, sub;
  const _InfoTile(this.icon, this.title, this.sub);

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: AppColors.primaryTint, borderRadius: AppRadius.smBorderRadius),
        child: Icon(icon, size: 18, color: AppColors.primaryMain),
      ),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: AppTextStyles.labelLarge),
        Text(sub, style: AppTextStyles.caption),
      ]),
    ]);
  }
}

class _TicketSelector extends StatelessWidget {
  final TicketTypeModel type;
  final int qty;
  final NumberFormat fmt;
  final ValueChanged<int> onChanged;
  const _TicketSelector(
      {required this.type, required this.qty, required this.fmt, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadius.mdBorderRadius,
        border: Border.all(
          color: qty > 0 ? AppColors.primaryMain : AppColors.borderDefault,
          width: qty > 0 ? 1.5 : 1,
        ),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(type.name, style: AppTextStyles.labelLarge),
            Text('${type.remaining} remaining', style: AppTextStyles.caption),
          ]),
        ),
        Text(fmt.format(type.price),
            style: AppTextStyles.labelLarge.copyWith(color: AppColors.primaryMain)),
        const SizedBox(width: 12),
        // Qty stepper
        Row(children: [
          _StepBtn(Icons.remove, () {
            if (qty > 0) onChanged(qty - 1);
          }),
          SizedBox(
            width: 28,
            child: Text(qty.toString(),
                textAlign: TextAlign.center,
                style: AppTextStyles.labelLarge),
          ),
          _StepBtn(Icons.add, () {
            if (qty < type.remaining && qty < type.maxBuy) onChanged(qty + 1);
          }),
        ]),
      ]),
    );
  }
}

class _StepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _StepBtn(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.borderDefault),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 14, color: AppColors.textBody),
      ),
    );
  }
}