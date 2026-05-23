import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/admin_stat_card.dart';
import '../theme.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadDashboard();
      context.read<AdminProvider>().loadAllEvents();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminProvider>(
      builder: (context, admin, _) {
        return RefreshIndicator(
          color: AppColors.primaryMain,
          onRefresh: () => admin.loadDashboard(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dashboard', style: AppTextStyles.h1),
                const SizedBox(height: 16),

                // ── Stat cards row 1 ──
                if (admin.isLoading)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  Row(children: [
                    Expanded(
                      child: AdminStatCard(
                        label: 'Total Users',
                        value: NumberFormat('#,###').format(admin.totalUsers),
                        trend: '+340 this week',
                        icon: Icons.people_outline,
                        accentColor: AppColors.primaryMain,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AdminStatCard(
                        label: 'Platform Revenue',
                        value: _currency.format(admin.totalRevenue),
                        trend: '+18% MoM',
                        icon: Icons.monetization_on_outlined,
                        accentColor: AppColors.successMain,
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: AdminStatCard(
                        label: 'Active Events',
                        value: admin.approvedEvents.toString(),
                        trend: '${admin.pendingEvents} pending review',
                        trendColor: AppColors.warningMain,
                        icon: Icons.event_available_outlined,
                        accentColor: AppColors.warningMain,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AdminStatCard(
                        label: 'Organizers',
                        value: admin.totalOrganizers.toString(),
                        trend: '+5 new',
                        icon: Icons.business_outlined,
                        accentColor: AppColors.primaryLight,
                      ),
                    ),
                  ]),
                  const SizedBox(height: 20),

                  // ── Recent activity ──
                  Row(children: [
                    Expanded(child: _RevenueChart()),
                    const SizedBox(width: 12),
                    Expanded(child: _RecentActivity()),
                  ]),
                  const SizedBox(height: 20),

                  // ── Latest events table ──
                  _LatestEventsTable(events: admin.allEvents),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RevenueChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May'];
    final values = [0.4, 0.6, 0.5, 0.75, 1.0];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Monthly Revenue', style: AppTextStyles.h4),
              Text('2026',
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textMuted)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 100,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(months.length, (i) {
                final isActive = i == months.length - 1;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: Duration(milliseconds: 400 + i * 80),
                          height: 70 * values[i],
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.primaryMain
                                : AppColors.primaryTint,
                            borderRadius: const BorderRadius.vertical(
                                top: AppRadius.sm),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(months[i],
                            style: AppTextStyles.caption.copyWith(
                                fontWeight: isActive
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: isActive
                                    ? AppColors.primaryMain
                                    : AppColors.textMuted)),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentActivity extends StatelessWidget {
  final _items = const [
    (color: Color(0xFF0FCB85), text: 'Coldplay Tour berhasil disetujui'),
    (color: Color(0xFF2D50E0), text: '128 pengguna baru bergabung hari ini'),
    (color: Color(0xFFFF5252), text: 'Pembelian massal terdeteksi sebagai Anomali'),
    (color: Color(0xFFFFB020), text: 'Electronic Nights disubmit untuk review'),
    (color: Color(0xFF0FCB85), text: 'Layout Rp 43.8M berhasil dikirim'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent Activity', style: AppTextStyles.h4),
          const SizedBox(height: 12),
          ..._items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 5),
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: item.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(item.text, style: AppTextStyles.bodySmall),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _LatestEventsTable extends StatelessWidget {
  final List events;
  const _LatestEventsTable({required this.events});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Latest Events', style: AppTextStyles.h4),
          ),
          // Header row
          Container(
            color: AppColors.surfacePage,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Expanded(flex: 3, child: Text('Event Name', style: AppTextStyles.tableHeader)),
                Expanded(flex: 2, child: Text('Organizer',  style: AppTextStyles.tableHeader)),
                Expanded(flex: 2, child: Text('Date',       style: AppTextStyles.tableHeader)),
                Expanded(flex: 1, child: Text('Genre',      style: AppTextStyles.tableHeader)),
                Expanded(flex: 2, child: Text('Status',     style: AppTextStyles.tableHeader)),
                Expanded(flex: 1, child: Text('Action',     style: AppTextStyles.tableHeader)),
              ],
            ),
          ),
          if (events.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text('Belum ada event', style: AppTextStyles.caption),
              ),
            )
          else
            ...events.take(5).map((e) => _EventRow(event: e)),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  final dynamic event;
  const _EventRow({required this.event});

  @override
  Widget build(BuildContext context) {
    final style = GenreBadgeStyle.forGenre(event.genre ?? '');
    final status = _parseStatus(event.status ?? 'pending');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.borderDefault, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(event.title ?? '',
                style: AppTextStyles.tableCell.copyWith(fontWeight: FontWeight.w500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
          Expanded(
            flex: 2,
            child: Text(event.organizerName ?? '',
                style: AppTextStyles.tableCell.copyWith(color: AppColors.textMuted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
          Expanded(
            flex: 2,
            child: Text(event.date ?? '',
                style: AppTextStyles.tableCell.copyWith(color: AppColors.textMuted)),
          ),
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: style.bg, borderRadius: AppRadius.pillBorderRadius),
              child: Text(event.genre ?? '',
                  style: AppTextStyles.labelSmall.copyWith(color: style.text),
                  overflow: TextOverflow.ellipsis),
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: AppDecorations.statusBadge(status),
              child: Text(status.label,
                  style: AppTextStyles.labelSmall.copyWith(color: status.textColor)),
            ),
          ),
          Expanded(
            flex: 1,
            child: TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                backgroundColor: AppColors.primaryTint,
                foregroundColor: AppColors.primaryMain,
                shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.smBorderRadius),
              ),
              child: Text('View', style: AppTextStyles.labelSmall),
            ),
          ),
        ],
      ),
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