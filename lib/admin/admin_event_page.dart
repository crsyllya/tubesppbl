import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../models/event_model.dart';
import '../theme.dart';

class AdminEventsPage extends StatefulWidget {
  const AdminEventsPage({super.key});
  @override
  State<AdminEventsPage> createState() => _AdminEventsPageState();
}

class _AdminEventsPageState extends State<AdminEventsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<AdminProvider>().loadAllEvents());
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminProvider>(builder: (context, admin, _) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('All Events', style: AppTextStyles.h1),
            const SizedBox(height: 16),
            Expanded(
              child: admin.isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primaryMain))
                  : admin.allEvents.isEmpty
                      ? const Center(child: Text('Belum ada event'))
                      : Container(
                          decoration: AppDecorations.card(),
                          child: Column(children: [
                            // Header
                            Container(
                              color: AppColors.surfacePage,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              child: Row(children: [
                                Expanded(flex: 3, child: Text('Event', style: AppTextStyles.tableHeader)),
                                Expanded(flex: 2, child: Text('Organizer', style: AppTextStyles.tableHeader)),
                                Expanded(flex: 2, child: Text('Date', style: AppTextStyles.tableHeader)),
                                Expanded(flex: 1, child: Text('Genre', style: AppTextStyles.tableHeader)),
                                Expanded(flex: 2, child: Text('Status', style: AppTextStyles.tableHeader)),
                              ]),
                            ),
                            Expanded(
                              child: ListView.builder(
                                itemCount: admin.allEvents.length,
                                itemBuilder: (_, i) =>
                                    _EventRow(admin.allEvents[i]),
                              ),
                            ),
                          ]),
                        ),
            ),
          ],
        ),
      );
    });
  }
}

class _EventRow extends StatelessWidget {
  final EventModel event;
  const _EventRow(this.event);

  EventStatus _parse(String s) {
    switch (s) {
      case 'approved': return EventStatus.approved;
      case 'rejected': return EventStatus.rejected;
      case 'active':   return EventStatus.active;
      default:         return EventStatus.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _parse(event.status);
    final genre  = GenreBadgeStyle.forGenre(event.genre);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.borderDefault, width: 0.5)),
      ),
      child: Row(children: [
        Expanded(flex: 3, child: Text(event.title,
            style: AppTextStyles.tableCell.copyWith(fontWeight: FontWeight.w500),
            maxLines: 1, overflow: TextOverflow.ellipsis)),
        Expanded(flex: 2, child: Text(event.organizerName,
            style: AppTextStyles.tableCell.copyWith(color: AppColors.textMuted),
            maxLines: 1, overflow: TextOverflow.ellipsis)),
        Expanded(flex: 2, child: Text(event.date,
            style: AppTextStyles.tableCell.copyWith(color: AppColors.textMuted))),
        Expanded(flex: 1, child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: genre.bg, borderRadius: AppRadius.pillBorderRadius),
          child: Text(event.genre,
              style: AppTextStyles.labelSmall.copyWith(color: genre.text),
              overflow: TextOverflow.ellipsis),
        )),
        Expanded(flex: 2, child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: AppDecorations.statusBadge(status),
          child: Text(status.label,
              style: AppTextStyles.labelSmall.copyWith(color: status.textColor)),
        )),
      ]),
    );
  }
}