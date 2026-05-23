import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/event_model.dart';
import '../theme.dart';

class EventVerifyCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback? onTap;

  const EventVerifyCard({
    super.key,
    required this.event,
    required this.onApprove,
    required this.onReject,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Slidable(
        key: ValueKey(event.id),
        // Swipe right → approve
        startActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.28,
          children: [
            CustomSlidableAction(
              onPressed: (_) => onApprove(),
              backgroundColor: AppColors.successMain,
              borderRadius: AppRadius.lgBorderRadius,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_outline,
                      color: Colors.white, size: 24),
                  const SizedBox(height: 4),
                  Text('Approve',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: Colors.white)),
                ],
              ),
            ),
          ],
        ),
        // Swipe left → reject
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.28,
          children: [
            CustomSlidableAction(
              onPressed: (_) => onReject(),
              backgroundColor: AppColors.errorMain,
              borderRadius: AppRadius.lgBorderRadius,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cancel_outlined,
                      color: Colors.white, size: 24),
                  const SizedBox(height: 4),
                  Text('Reject',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: Colors.white)),
                ],
              ),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: AppDecorations.card(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(event.title,
                          style: AppTextStyles.h4,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                    _GenreBadge(genre: event.genre),
                  ],
                ),
                const SizedBox(height: 6),
                _InfoRow(Icons.person_outline, event.organizerName),
                _InfoRow(Icons.calendar_today_outlined, event.date),
                _InfoRow(Icons.location_on_outlined, event.venue),
                _InfoRow(Icons.people_outline,
                    '${event.capacity.toString()} capacity'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _StatusChip(event.status),
                    const Spacer(),
                    // Manual buttons (fallback to swipe gesture)
                    _ActionButton(
                      label: 'Reject',
                      color: AppColors.errorMain,
                      bgColor: AppColors.errorTint,
                      onTap: onReject,
                    ),
                    const SizedBox(width: 8),
                    _ActionButton(
                      label: 'Approve',
                      color: AppColors.successText,
                      bgColor: AppColors.successTint,
                      onTap: onApprove,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 13, color: AppColors.textMuted),
          const SizedBox(width: 5),
          Expanded(
            child: Text(text,
                style: AppTextStyles.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

class _GenreBadge extends StatelessWidget {
  final String genre;
  const _GenreBadge({required this.genre});

  @override
  Widget build(BuildContext context) {
    final style = GenreBadgeStyle.forGenre(genre);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: AppRadius.pillBorderRadius,
      ),
      child: Text(genre,
          style: AppTextStyles.labelSmall.copyWith(color: style.text)),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip(this.status);

  @override
  Widget build(BuildContext context) {
    final s = _parseStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: AppDecorations.statusBadge(s),
      child: Text(s.label,
          style: AppTextStyles.labelSmall.copyWith(color: s.textColor)),
    );
  }

  EventStatus _parseStatus(String s) {
    switch (s) {
      case 'approved': return EventStatus.approved;
      case 'rejected': return EventStatus.rejected;
      case 'active':   return EventStatus.active;
      case 'draft':    return EventStatus.draft;
      default:         return EventStatus.pending;
    }
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;
  const _ActionButton({
    required this.label,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppRadius.pillBorderRadius,
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Text(label,
            style: AppTextStyles.labelSmall.copyWith(color: color)),
      ),
    );
  }
}