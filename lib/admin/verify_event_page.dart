import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/event_verify_card.dart';
import '../theme.dart';

class VerifyEventPage extends StatefulWidget {
  const VerifyEventPage({super.key});

  @override
  State<VerifyEventPage> createState() => _VerifyEventPageState();
}

class _VerifyEventPageState extends State<VerifyEventPage> {
  String _genreFilter = 'All';
  final _genres = ['All', 'Festival', 'Concert', 'DJ Event', 'Showcase'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadPendingEvents();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminProvider>(
      builder: (context, admin, _) {
        final pendingCount = admin.pendingList.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header & stats ──
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Event Verification', style: AppTextStyles.h1),
                  const SizedBox(height: 14),
                  Row(children: [
                    _MiniStat(
                      label: 'Pending review',
                      value: pendingCount.toString(),
                      valueColor: AppColors.warningMain,
                    ),
                    const SizedBox(width: 10),
                    _MiniStat(
                      label: 'Approved today',
                      value: admin.approvedEvents.toString(),
                      valueColor: AppColors.successMain,
                    ),
                    const SizedBox(width: 10),
                    _MiniStat(
                      label: 'Rejected today',
                      value: admin.rejectedEvents.toString(),
                      valueColor: AppColors.errorMain,
                    ),
                    const SizedBox(width: 10),
                    _MiniStat(
                      label: 'Avg. review time',
                      value: '4.2h',
                      valueColor: AppColors.primaryMain,
                    ),
                  ]),
                ],
              ),
            ),

            // ── Filter bar ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Pending events', style: AppTextStyles.h4),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _genres.map((g) {
                        final isSelected = _genreFilter == g;
                        return Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: GestureDetector(
                            onTap: () => setState(() => _genreFilter = g),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryMain
                                    : AppColors.surfaceCard,
                                borderRadius: AppRadius.pillBorderRadius,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryMain
                                      : AppColors.borderDefault,
                                ),
                              ),
                              child: Text(
                                g,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textBody,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // ── Hint banner ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: AppRadius.mdBorderRadius,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.swipe, size: 16, color: AppColors.primaryMain),
                    const SizedBox(width: 8),
                    Text('Swipe kanan → Approve  |  Swipe kiri → Reject',
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.primaryDark)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // ── Event list ──
            Expanded(
              child: admin.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primaryMain))
                  : admin.pendingList.isEmpty
                      ? _EmptyPending()
                      : RefreshIndicator(
                          color: AppColors.primaryMain,
                          onRefresh: () => admin.loadPendingEvents(),
                          child: ListView.builder(
                            padding: const EdgeInsets.only(bottom: 20),
                            itemCount: admin.pendingList.length,
                            itemBuilder: (context, i) {
                              final event = admin.pendingList[i];
                              return EventVerifyCard(
                                event: event,
                                onApprove: () => _confirmApprove(admin, event.id!),
                                onReject:  () => _confirmReject(admin, event.id!),
                              );
                            },
                          ),
                        ),
            ),
          ],
        );
      },
    );
  }

  void _confirmApprove(AdminProvider admin, int eventId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Approve Event?', style: AppTextStyles.h3),
        content: Text(
            'Event ini akan ditampilkan ke semua visitor.',
            style: AppTextStyles.body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.successMain),
            onPressed: () {
              Navigator.pop(context);
              admin.approveEvent(eventId);
              _showSnack('Event berhasil diapprove ✓', AppColors.successMain);
            },
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  void _confirmReject(AdminProvider admin, int eventId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Reject Event?', style: AppTextStyles.h3),
        content: Text('Event akan ditolak dan tidak ditampilkan.',
            style: AppTextStyles.body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.errorMain),
            onPressed: () {
              Navigator.pop(context);
              admin.rejectEvent(eventId);
              _showSnack('Event ditolak', AppColors.errorMain);
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorderRadius),
    ));
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  const _MiniStat(
      {required this.label, required this.value, required this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: AppDecorations.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: AppTextStyles.caption, maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(value,
                style: AppTextStyles.statValue
                    .copyWith(fontSize: 22, color: valueColor)),
          ],
        ),
      ),
    );
  }
}

class _EmptyPending extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline,
              size: 56, color: AppColors.successMain),
          const SizedBox(height: 12),
          Text('Semua event sudah diverifikasi!',
              style: AppTextStyles.h4.copyWith(color: AppColors.successMain)),
          const SizedBox(height: 4),
          Text('Tidak ada event yang perlu direview.',
              style: AppTextStyles.caption),
        ],
      ),
    );
  }
}