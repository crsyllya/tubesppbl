import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/event_card.dart';
import '../theme.dart';
import 'event_detail_page.dart';

class VisitorHomePage extends StatefulWidget {
  const VisitorHomePage({super.key});
  @override
  State<VisitorHomePage> createState() => _VisitorHomePageState();
}

class _VisitorHomePageState extends State<VisitorHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<EventProvider>().loadApprovedEvents());
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<EventProvider>();
    final user = context.watch<UserProvider>().currentUser;
    final events = prov.approvedEvents;
    final featured = events.isNotEmpty ? events.first : null;

    return Scaffold(
      backgroundColor: AppColors.surfacePage,
      body: RefreshIndicator(
        color: AppColors.primaryMain,
        onRefresh: () => prov.loadApprovedEvents(),
        child: CustomScrollView(
          slivers: [
            // ── Hero header ──
            SliverToBoxAdapter(
              child: Container(
                decoration: AppDecorations.heroBanner,
                padding: const EdgeInsets.fromLTRB(20, 52, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Featured tag
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: AppRadius.pillBorderRadius,
                        border: Border.all(color: Colors.white30),
                      ),
                      child: Text('Featured Tonight',
                          style: AppTextStyles.labelSmall.copyWith(color: Colors.white)),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      featured?.title ?? 'EventEast',
                      style: AppTextStyles.h1.copyWith(
                          color: Colors.white, fontSize: 28, height: 1.2),
                    ),
                    if (featured != null) ...[
                      const SizedBox(height: 6),
                      Text('${featured.venue} · ${featured.date}',
                          style: AppTextStyles.caption.copyWith(color: Colors.white70)),
                    ],
                    const SizedBox(height: 20),
                    // Genre filters
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['All', 'Jazz', 'Rock', 'Indie', 'DJ/EDM', 'Pop'].map((g) {
                          final sel = prov.genreFilter == g;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => prov.setGenreFilter(g),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: sel
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.15),
                                  borderRadius: AppRadius.pillBorderRadius,
                                ),
                                child: Text(g,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: sel ? AppColors.primaryDark : Colors.white,
                                    )),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Upcoming horizontal scroll ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Upcoming', style: AppTextStyles.h4),
                    TextButton(onPressed: () {}, child: Text('See all',
                        style: AppTextStyles.label.copyWith(color: AppColors.primaryMain))),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: prov.isLoading
                  ? const SizedBox(height: 140,
                      child: Center(child: CircularProgressIndicator(color: AppColors.primaryMain)))
                  : SizedBox(
                      height: 200,
                      child: events.isEmpty
                          ? Center(child: Text('Belum ada event', style: AppTextStyles.caption))
                          : ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                              itemCount: events.take(6).length,
                              itemBuilder: (_, i) => EventCardLarge(
                                event: events[i],
                                onTap: () => _toDetail(context, events[i]),
                              ),
                            ),
                    ),
            ),

            // ── This Weekend ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('This Weekend', style: AppTextStyles.h4),
                    TextButton(onPressed: () {}, child: Text('See all',
                        style: AppTextStyles.label.copyWith(color: AppColors.primaryMain))),
                  ],
                ),
              ),
            ),

            SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  final e = prov.filteredApprovedEvents[i];
                  final badges = ['On Sale', 'On Sale', 'Few Left'];
                  return EventCard(
                    event: e,
                    badge: i < badges.length ? badges[i] : null,
                    onTap: () => _toDetail(context, e),
                  );
                },
                childCount: prov.filteredApprovedEvents.length,
              ),
            ),

            const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
          ],
        ),
      ),
    );
  }

  void _toDetail(BuildContext context, event) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => EventDetailPage(event: event)));
  }
}