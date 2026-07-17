import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ergasiagr/main.dart'; // global presence
import 'package:ergasiagr/features/home/ui/home_screen.dart';
import 'package:ergasiagr/features/profile/ui/profile_screen.dart';
import 'package:ergasiagr/features/job/ui/job_market_screen.dart';
import 'package:ergasiagr/features/chat/ui/chats_screen.dart';
import 'package:ergasiagr/services/location_service.dart';
import 'package:ergasiagr/services/job_notification_service.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/l10n/app_localizations.dart';
import 'package:ergasiagr/core/widgets/offline_banner.dart';

class AppScaffold extends StatefulWidget {
  const AppScaffold({super.key, this.isGuest = false});
  final bool isGuest;

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  int _index = 0;
  final _loc = LocationService();

  late final List<Widget> _pages;

  void _touch() => presence.userInteraction();

  @override
  void initState() {
    super.initState();
    _pages = [
      HomeScreen(onGoToJobs: () => setState(() => _index = 1)),
      const JobMarketScreen(),
      const ChatsScreen(),
      const ProfileScreen(),
    ];
    _loc.updateMyLocation();
    // ignore: unawaited_futures
    presence.start();
    // ignore: unawaited_futures
    JobNotificationService.instance.start();
  }

  @override
  void dispose() {
    JobNotificationService.instance.dispose();
    super.dispose();
  }

  void _showGuestLoginPrompt(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 40, color: Colors.black54),
            const SizedBox(height: 12),
            const Text(
              'Απαιτείται λογαριασμός',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Δημιούργησε λογαριασμό για να αποκτήσεις πρόσβαση σε αυτή τη λειτουργία.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await FirebaseAuth.instance.signOut();
                },
                child: const Text('Σύνδεση / Εγγραφή'),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Παραμονή ως επισκέπτης'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _markJobsSeen() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'lastSeenJobPostsAt': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }

  Widget _badgeIcon({
    required IconData icon,
    required IconData selectedIcon,
    required bool selected,
    required int count,
  }) {
    final base = Icon(selected ? selectedIcon : icon);
    if (count == 0) return base;
    final showNumber = count > 1;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        base,
        Positioned(
          right: showNumber ? -8 : -2,
          top: showNumber ? -5 : -2,
          child: showNumber
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white, width: 1.2),
                  ),
                  child: Text(
                    count > 99 ? '99+' : count.toString(),
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                )
              : Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.6),
                  ),
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = [l10n.home, l10n.jobs, l10n.chat, l10n.profile];
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null || widget.isGuest) {
      return _baseScaffold(
        context,
        labels: labels,
        showJobsBadge: false,
        totalUnread: 0,
        onSelect: (i) {
          if (widget.isGuest && i != 0 && i != 1) {
            _showGuestLoginPrompt(context);
            return;
          }
          setState(() => _index = i);
        },
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, userSnap) {
        final userData = userSnap.data?.data() ?? {};
        final lastSeenStr = userData['lastSeenJobPostsAt'] as String?;
        final lastSeenDt = lastSeenStr != null ? DateTime.tryParse(lastSeenStr) : null;

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('job_posts')
              .orderBy('createdAt', descending: true)
              .limit(1)
              .snapshots(),
          builder: (context, jobSnap) {
            bool showJobsBadge = false;
            if (jobSnap.hasData && jobSnap.data!.docs.isNotEmpty) {
              final data = jobSnap.data!.docs.first.data();
              final createdAt = data['createdAt'];
              DateTime? createdAtDt;
              if (createdAt is Timestamp) {
                createdAtDt = createdAt.toDate();
              } else if (createdAt is String) {
                createdAtDt = DateTime.tryParse(createdAt);
              }
              final createdBy = (data['createdBy'] ?? '').toString().trim();
              if (createdAtDt != null) {
                if (lastSeenDt == null) {
                  showJobsBadge = createdBy.isNotEmpty && createdBy != uid;
                } else {
                  showJobsBadge = createdAtDt.isAfter(lastSeenDt) && createdBy != uid;
                }
              }
            }

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('inbox_$uid')
                  .where('hidden', isEqualTo: false)
                  .snapshots(),
              builder: (context, unreadSnap) {
                int totalUnread = 0;
                if (unreadSnap.hasData) {
                  for (final doc in unreadSnap.data!.docs) {
                    final cnt = doc.data()['unreadCount'];
                    if (cnt is int && cnt > 0) totalUnread += cnt;
                  }
                }

                return _baseScaffold(
                  context,
                  labels: labels,
                  showJobsBadge: showJobsBadge,
                  totalUnread: totalUnread,
                  onSelect: (i) async {
                    setState(() => _index = i);
                    if (i == 1) await _markJobsSeen();
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _baseScaffold(
    BuildContext context, {
    required List<String> labels,
    required bool showJobsBadge,
    required int totalUnread,
    required ValueChanged<int> onSelect,
  }) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _touch(),
      onPointerMove: (_) => _touch(),
      onPointerSignal: (_) => _touch(),
      child: Scaffold(
        backgroundColor: AppColors.bg,
        extendBody: true,
        body: Column(
          children: [
            const OfflineBanner(),
            if (widget.isGuest)
              Material(
                color: AppColors.primary,
                child: InkWell(
                  onTap: () async => await FirebaseAuth.instance.signOut(),
                  child: const SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      child: Text(
                        'Περιηγείσαι ως επισκέπτης — Πάτα εδώ για σύνδεση / εγγραφή',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Expanded(child: _pages[_index]),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border, width: 1.5)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 64,
              child: NavigationBar(
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                shadowColor: Colors.transparent,
                elevation: 0,
                height: 64,
                selectedIndex: _index,
                onDestinationSelected: (i) {
                  HapticFeedback.selectionClick();
                  onSelect(i);
                },
                indicatorColor: AppColors.accent2,
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home),
                    label: labels[0],
                  ),
                  NavigationDestination(
                    icon: _badgeIcon(
                      icon: Icons.work_outline,
                      selectedIcon: Icons.work,
                      selected: _index == 1,
                      count: showJobsBadge ? 1 : 0,
                    ),
                    selectedIcon: _badgeIcon(
                      icon: Icons.work_outline,
                      selectedIcon: Icons.work,
                      selected: true,
                      count: showJobsBadge ? 1 : 0,
                    ),
                    label: labels[1],
                  ),
                  NavigationDestination(
                    icon: _badgeIcon(
                      icon: Icons.chat_bubble_outline,
                      selectedIcon: Icons.chat_bubble,
                      selected: _index == 2,
                      count: totalUnread,
                    ),
                    selectedIcon: _badgeIcon(
                      icon: Icons.chat_bubble_outline,
                      selectedIcon: Icons.chat_bubble,
                      selected: true,
                      count: totalUnread,
                    ),
                    label: labels[2],
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.person_outline),
                    selectedIcon: const Icon(Icons.person),
                    label: labels[3],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
