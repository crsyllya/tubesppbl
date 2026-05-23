import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../theme.dart';

class EventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback? onTap;
  final String? badge; // e.g. "Hot", "On Sale", "Few Left"

  const EventCard({
    super.key,
    required this.event,
    this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        padding: const EdgeInsets.all(12),
        decoration: AppDecorations.card(),
        child: Row(
          children: [
            // Thumbnail placeholder
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: AppRadius.mdBorderRadius,
                image: event.bannerPath != null
                    ? DecorationImage(
                        image: AssetImage(event.bannerPath!),
                        fit: BoxFit.cover)
                    : null,
              ),
              child: event.bannerPath == null
                  ? const Icon(Icons.music_note, color: AppColors.primaryMain)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title,
                      style: AppTextStyles.labelLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text('${event.date} · ${event.venue}',
                      style: AppTextStyles.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  _GenreBadge(event.genre),
                ],
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 8),
              _BadgeChip(badge!),
            ],
          ],
        ),
      ),
    );
  }
}

// Larger card for "Upcoming" horizontal scroll
class EventCardLarge extends StatelessWidget {
  final EventModel event;
  final VoidCallback? onTap;

  const EventCardLarge({super.key, required this.event, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: 12),
        decoration: AppDecorations.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 110,
              decoration: BoxDecoration(
                color: AppColors.primaryDark,
                borderRadius: const BorderRadius.vertical(top: AppRadius.lg),
              ),
              child: Stack(
                children: [
                  if (event.bannerPath != null)
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: AppRadius.lg),
                      child: Image.asset(event.bannerPath!,
                          width: double.infinity,
                          height: 110,
                          fit: BoxFit.cover),
                    ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: _GenreBadge(event.genre),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title,
                      style: AppTextStyles.labelLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(event.date,
                      style: AppTextStyles.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GenreBadge extends StatelessWidget {
  final String genre;
  const _GenreBadge(this.genre);

  @override
  Widget build(BuildContext context) {
    final style = GenreBadgeStyle.forGenre(genre);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: style.bg, borderRadius: AppRadius.pillBorderRadius),
      child: Text(genre,
          style: AppTextStyles.labelSmall.copyWith(color: style.text)),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final String label;
  const _BadgeChip(this.label);

  Color get _color {
    switch (label.toLowerCase()) {
      case 'hot':      return AppColors.errorMain;
      case 'few left': return AppColors.warningMain;
      default:         return AppColors.successMain;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: AppRadius.pillBorderRadius,
        border: Border.all(color: _color.withOpacity(0.3)),
      ),
      child: Text(label,
          style: AppTextStyles.labelSmall.copyWith(color: _color)),
    );
  }
}