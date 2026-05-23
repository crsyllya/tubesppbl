import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/admin_provider.dart';
import '../../models/user_model.dart';
import '../theme.dart';

class ManageUserPage extends StatefulWidget {
  const ManageUserPage({super.key});

  @override
  State<ManageUserPage> createState() => _ManageUserPageState();
}

class _ManageUserPageState extends State<ManageUserPage> {
  String _filter = 'All';
  final _filters = ['All', 'Visitor', 'Organizer', 'Banned'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadAllUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminProvider>(builder: (context, admin, _) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('User Management', style: AppTextStyles.h1),
                const SizedBox(height: 14),
                Row(children: [
                  _UserStat('Total Users',  admin.totalUsers.toString(),    isHighlight: false),
                  const SizedBox(width: 10),
                  _UserStat('Visitors',     admin.totalVisitors.toString(), isHighlight: false),
                  const SizedBox(width: 10),
                  _UserStat('Organizers',   admin.totalOrganizers.toString(), isHighlight: false),
                  const SizedBox(width: 10),
                  _UserStat('Banned',       admin.totalBanned.toString(),   isHighlight: true),
                ]),
              ],
            ),
          ),

          // Table container
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: AppDecorations.card(),
              child: Column(
                children: [
                  // Filter bar
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Text('All users', style: AppTextStyles.h4),
                        const Spacer(),
                        ..._filters.map((f) {
                          final selected = _filter == f;
                          return Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: GestureDetector(
                              onTap: () => setState(() => _filter = f),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.primaryMain
                                      : Colors.transparent,
                                  borderRadius: AppRadius.pillBorderRadius,
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.primaryMain
                                        : AppColors.borderDefault,
                                  ),
                                ),
                                child: Text(f,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: selected
                                          ? Colors.white
                                          : AppColors.textBody,
                                    )),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),

                  // Table header
                  Container(
                    color: AppColors.surfacePage,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: Row(
                      children: [
                        Expanded(flex: 3, child: Text('User',       style: AppTextStyles.tableHeader)),
                        Expanded(flex: 3, child: Text('Email',      style: AppTextStyles.tableHeader)),
                        Expanded(flex: 2, child: Text('Role',       style: AppTextStyles.tableHeader)),
                        Expanded(flex: 2, child: Text('Joined',     style: AppTextStyles.tableHeader)),
                        Expanded(flex: 2, child: Text('Status',     style: AppTextStyles.tableHeader)),
                      ],
                    ),
                  ),

                  // User rows
                  Expanded(
                    child: admin.isLoading
                        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryMain))
                        : _filteredUsers(admin).isEmpty
                            ? Center(
                                child: Text('Tidak ada user',
                                    style: AppTextStyles.caption))
                            : ListView.builder(
                                itemCount: _filteredUsers(admin).length,
                                itemBuilder: (context, i) =>
                                    _UserRow(
                                      user: _filteredUsers(admin)[i],
                                      onBanToggle: (isBanned) =>
                                          admin.toggleBanUser(
                                              _filteredUsers(admin)[i].id!,
                                              isBanned),
                                    ),
                              ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      );
    });
  }

  List<UserModel> _filteredUsers(AdminProvider admin) {
    switch (_filter) {
      case 'Visitor':   return admin.visitorUsers;
      case 'Organizer': return admin.organizerUsers;
      case 'Banned':    return admin.bannedUsers;
      default:          return admin.allUsers.where((u) => u.role != 'admin').toList();
    }
  }
}

class _UserStat extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlight;
  const _UserStat(this.label, this.value, {this.isHighlight = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: AppDecorations.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.caption),
            const SizedBox(height: 4),
            Text(value,
                style: AppTextStyles.statValue.copyWith(
                  fontSize: 22,
                  color: isHighlight ? AppColors.errorMain : AppColors.textHeading,
                )),
          ],
        ),
      ),
    );
  }
}

class _UserRow extends StatelessWidget {
  final UserModel user;
  final ValueChanged<bool> onBanToggle;
  const _UserRow({required this.user, required this.onBanToggle});

  @override
  Widget build(BuildContext context) {
    final joined = user.joinedAt != null
        ? DateFormat('dd MMM yyyy').format(DateTime.parse(user.joinedAt!))
        : '-';
    final roleStyle = _roleStyle(user.role);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
            bottom: BorderSide(color: AppColors.borderDefault, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primaryTint,
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.primaryMain),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(user.name,
                    style: AppTextStyles.tableCell
                        .copyWith(fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
            ]),
          ),
          Expanded(
            flex: 3,
            child: Text(user.email,
                style: AppTextStyles.tableCell
                    .copyWith(color: AppColors.textMuted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: roleStyle.$1,
                borderRadius: AppRadius.pillBorderRadius,
              ),
              child: Text(user.role,
                  style: AppTextStyles.labelSmall
                      .copyWith(color: roleStyle.$2)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(joined,
                style: AppTextStyles.tableCell
                    .copyWith(color: AppColors.textMuted)),
          ),
          Expanded(
            flex: 2,
            child: Switch(
              value: user.isBanned,
              onChanged: onBanToggle,
              activeColor: AppColors.errorMain,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color) _roleStyle(String role) {
    switch (role) {
      case 'organizer': return (AppColors.primaryTint, AppColors.primaryDark);
      case 'admin':     return (AppColors.warningTint, AppColors.warningText);
      default:          return (AppColors.surfacePage, AppColors.textMuted);
    }
  }
}