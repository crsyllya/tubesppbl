import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/event_model.dart';
import '../theme.dart';
import 'create_event_page.dart';

class MyEventsPage extends StatefulWidget {
  const MyEventsPage({super.key});
  @override
  State<MyEventsPage> createState() => _MyEventsPageState();
}

class _MyEventsPageState extends State<MyEventsPage> {
  String _filter = 'All';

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
    final prov = context.watch<EventProvider>();

    List<EventModel> displayed;
    switch (_filter) {
      case 'Active':  displayed = prov.myApprovedEvents; break;
      case 'Pending': displayed = prov.myPendingEvents;  break;
      case 'Rejected':displayed = prov.myRejectedEvents; break;
      default:        displayed = prov.myEvents;
    }

    return Scaffold(
      backgroundColor: AppColors.surfacePage,
      appBar: AppBar(title: const Text('My Events')),
      body: Column(
        children: [
          // Filter chips
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Active', 'Pending', 'Rejected'].map((f) {
                  final sel = _filter == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f),
                      selected: sel,
                      onSelected: (_) => setState(() => _filter = f),
                      selectedColor: AppColors.primaryMain,
                      backgroundColor: AppColors.surfaceCard,
                      labelStyle: AppTextStyles.labelSmall.copyWith(
                          color: sel ? Colors.white : AppColors.textBody),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          Expanded(
            child: prov.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primaryMain))
                : displayed.isEmpty
                    ? _Empty(onAdd: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const CreateEventPage())))
                    : RefreshIndicator(
                        color: AppColors.primaryMain,
                        onRefresh: () => prov.loadMyEvents(
                            context.read<UserProvider>().currentUser!.id!),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                          itemCount: displayed.length,
                          itemBuilder: (_, i) => _MyEventCard(event: displayed[i]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _MyEventCard extends StatelessWidget {
  final EventModel event;
  const _MyEventCard({required this.event});

  EventStatus _parse(String s) {
    switch (s) {
      case 'approved': return EventStatus.approved;
      case 'rejected': return EventStatus.rejected;
      default:         return EventStatus.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _parse(event.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppDecorations.card(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(event.title,
                  style: AppTextStyles.h4,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: AppDecorations.statusBadge(status),
              child: Text(status.label,
                  style: AppTextStyles.labelSmall.copyWith(color: status.textColor)),
            ),
          ]),
          const SizedBox(height: 4),
          Text('${event.date} · ${event.venue}',
              style: AppTextStyles.caption),
          const SizedBox(height: 12),

          // Stats row
          Row(children: [
            _Stat('1,840', 'Sold'),
            _Stat('2,000', 'Cap'),
            _Stat('92%', 'Rate'),
            _Stat('Rp22M', 'Rev'),
          ]),
          const SizedBox(height: 12),

          Row(children: [
            _ActionBtn(Icons.edit_outlined, 'Edit', AppColors.primaryTint, AppColors.primaryMain, () {}),
            const SizedBox(width: 8),
            _ActionBtn(Icons.bar_chart_outlined, 'Stats', AppColors.successTint, AppColors.successText, () {}),
            const SizedBox(width: 8),
            if (event.status == 'approved')
              _ActionBtn(Icons.pause_circle_outline, 'Pause', AppColors.warningTint, AppColors.warningText, () {}),
          ]),

          if (event.status == 'rejected') ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.errorTint,
                borderRadius: AppRadius.mdBorderRadius,
              ),
              child: Row(children: [
                Icon(Icons.info_outline, size: 14, color: AppColors.errorText),
                const SizedBox(width: 6),
                Expanded(child: Text('Event ini ditolak oleh Admin.',
                    style: AppTextStyles.caption.copyWith(color: AppColors.errorText))),
              ]),
            ),
          ],

          if (event.status == 'pending') ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warningTint,
                borderRadius: AppRadius.mdBorderRadius,
              ),
              child: Row(children: [
                Icon(Icons.hourglass_top_outlined, size: 14, color: AppColors.warningText),
                const SizedBox(width: 6),
                Expanded(child: Text('Admin sedang mereview submission kamu.',
                    style: AppTextStyles.caption.copyWith(color: AppColors.warningText))),
              ]),
            ),
          ],
        ]),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value, label;
  const _Stat(this.value, this.label);
  @override
  Widget build(BuildContext context) {
    return Expanded(child: Column(children: [
      Text(value, style: AppTextStyles.labelLarge.copyWith(color: AppColors.textHeading)),
      Text(label, style: AppTextStyles.caption),
    ]));
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg, fg;
  final VoidCallback onTap;
  const _ActionBtn(this.icon, this.label, this.bg, this.fg, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bg, borderRadius: AppRadius.pillBorderRadius),
        child: Row(children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(label, style: AppTextStyles.labelSmall.copyWith(color: fg)),
        ]),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final VoidCallback onAdd;
  const _Empty({required this.onAdd});
  @override
  Widget build(BuildContext context) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.event_outlined, size: 56, color: AppColors.textMuted),
      const SizedBox(height: 12),
      Text('Belum ada event', style: AppTextStyles.h4.copyWith(color: AppColors.textMuted)),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: onAdd,
        icon: const Icon(Icons.add),
        label: const Text('Buat Event Baru'),
      ),
    ]));
  }
}