import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/user_provider.dart';
import '../../providers/event_provider.dart';
import '../theme.dart';
import 'create_event_page.dart';
import 'my_event_page.dart';

class OrganizerHomePage extends StatefulWidget {
  const OrganizerHomePage({super.key});
  @override
  State<OrganizerHomePage> createState() => _OrganizerHomePageState();
}

class _OrganizerHomePageState extends State<OrganizerHomePage> {
  final _fmt = NumberFormat.compact(locale: 'id_ID');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<UserProvider>().currentUser?.id;
      if (uid != null) context.read<EventProvider>().loadMyEvents(uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user   = context.watch<UserProvider>().currentUser;
    final events = context.watch<EventProvider>();
    final pending = events.myPendingEvents.length;

    return Scaffold(
      backgroundColor: AppColors.surfacePage,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryMain,
          onRefresh: () => events.loadMyEvents(user!.id!),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──
                Container(
                  decoration: AppDecorations.heroBanner,
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Good morning',
                                  style: AppTextStyles.caption.copyWith(
                                      color: Colors.white60)),
                              Text(user?.name ?? 'Organizer',
                                  style: AppTextStyles.h2
                                      .copyWith(color: Colors.white)),
                            ],
                          ),
                          CircleAvatar(
                            backgroundColor: Colors.white.withOpacity(0.15),
                            child: Text(
                              (user?.name ?? 'O')[0].toUpperCase(),
                              style: AppTextStyles.h3.copyWith(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      if (pending > 0) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: AppRadius.mdBorderRadius,
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Row(children: [
                            const Icon(Icons.hourglass_top_outlined,
                                color: Colors.amber, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              '$pending event${pending > 1 ? 's' : ''} pending review',
                              style: AppTextStyles.body.copyWith(color: Colors.white),
                            ),
                          ]),
                        ),
                      ],
                    ],
                  ),
                ),

                // ── Stat cards ──
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Expanded(child: _StatMini(
                      label: 'Revenue',
                      value: 'Rp22.5M',
                      sub: '+12%',
                      subColor: AppColors.successMain,
                      showChart: true,
                    )),
                    const SizedBox(width: 10),
                    Expanded(child: _StatMini(
                      label: 'Tickets sold',
                      value: '1,840',
                      sub: '+8%',
                      subColor: AppColors.successMain,
                      showChart: true,
                    )),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: [
                    Expanded(child: _StatMini(
                      label: 'Events',
                      value: events.myEvents.length.toString(),
                      sub: '${events.myPendingEvents.length} upcoming',
                      subColor: AppColors.primaryMain,
                    )),
                    const SizedBox(width: 10),
                    Expanded(child: _StatMini(
                      label: 'Sell rate',
                      value: '74%',
                      sub: '-3%',
                      subColor: AppColors.errorMain,
                    )),
                  ]),
                ),

                // ── My Events quick list ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('My Events', style: AppTextStyles.h4),
                      TextButton(
                        onPressed: () {},
                        child: const Text('+ New'),
                      ),
                    ],
                  ),
                ),

                if (events.myEvents.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(children: [
                        Icon(Icons.event_outlined,
                            size: 48, color: AppColors.textMuted),
                        const SizedBox(height: 8),
                        Text('Belum ada event.',
                            style: AppTextStyles.body.copyWith(
                                color: AppColors.textMuted)),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const CreateEventPage())),
                          icon: const Icon(Icons.add),
                          label: const Text('Buat Event Baru'),
                        ),
                      ]),
                    ),
                  )
                else
                  ...events.myEvents.take(6).map((e) {
                    final status = _parseStatus(e.status);
                    return Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: AppDecorations.card(),
                      child: Row(children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.title,
                                  style: AppTextStyles.labelLarge,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text('${e.date} · ${e.venue}',
                                  style: AppTextStyles.caption,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text('Rp22M',
                            style: AppTextStyles.labelLarge
                                .copyWith(color: AppColors.successMain)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: AppDecorations.statusBadge(status),
                          child: Text(status.label,
                              style: AppTextStyles.labelSmall
                                  .copyWith(color: status.textColor)),
                        ),
                      ]),
                    );
                  }),

                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }

  EventStatus _parseStatus(String s) {
    switch (s) {
      case 'approved': return EventStatus.approved;
      case 'rejected': return EventStatus.rejected;
      default:         return EventStatus.pending;
    }
  }
}

class _StatMini extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color subColor;
  final bool showChart;
  const _StatMini({
    required this.label,
    required this.value,
    required this.sub,
    required this.subColor,
    this.showChart = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppDecorations.card(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: AppTextStyles.statLabel),
            const SizedBox(height: 4),
            Text(value, style: AppTextStyles.h3),
            const SizedBox(height: 2),
            Text(sub, style: AppTextStyles.labelSmall.copyWith(color: subColor)),
          ]),
          if (showChart)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [0.4, 0.6, 0.5, 0.75, 1.0, 0.85, 0.9]
                  .map((v) => Container(
                        width: 5,
                        height: 28 * v,
                        margin: const EdgeInsets.only(left: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primaryMain.withOpacity(0.5 + v * 0.4),
                          borderRadius: const BorderRadius.vertical(
                              top: AppRadius.sm),
                        ),
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }
}