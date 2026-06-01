import 'dart:ui';

import 'package:mixalis_app/services/push_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mixalis_app/main.dart'; // global presence
import 'package:mixalis_app/features/home/ui/home_screen.dart';
import 'package:mixalis_app/features/profile/ui/profile_screen.dart';
import 'package:mixalis_app/features/job/ui/job_market_screen.dart';
import 'package:mixalis_app/features/chat/ui/chats_screen.dart';
import 'package:mixalis_app/features/map/ui/map_screen.dart';
import 'package:mixalis_app/services/location_service.dart';
import 'package:mixalis_app/features/auth/ui/login_screen.dart';

// ✅ l10n
import 'package:mixalis_app/l10n/app_localizations.dart';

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
      HomeScreen(onGoToJobs: () => setState(() => _index = 2)),
      const ProfileScreen(),
      const JobMarketScreen(),
      const ChatsScreen(),
      const MapScreen(),
    ];
    _loc.updateMyLocation();

    // Presence: write online state immediately on app open (covers both
    // fresh sign-ins and persistent sessions where onAuthSignedIn was
    // never called this launch). Also registers the lifecycle observer
    // so going to background sets offline correctly.
    // ignore: unawaited_futures
    presence.start();

    // Push notifications: παίρνει token και το αποθηκεύει στο users/{uid}
    // ignore: unawaited_futures
    PushService.init();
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
      'lastSeenJobPostsAt': FieldValue.serverTimestamp(),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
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

    final titles = [
      l10n.home,
      l10n.profile,
      l10n.jobs,
      l10n.chat,
      l10n.mapTitle,
    ];

    final uid = FirebaseAuth.instance.currentUser?.uid;

    // κρατά design, απλά χωρίς badges αν δεν έχει φορτώσει user
    if (uid == null || widget.isGuest) {
      return _baseScaffold(
        context,
        l10n: l10n,
        titles: titles,
        showJobsBadge: false,
        totalUnread: 0,
        onSelect: (i) {
          // Guest: μόνο home(0) και jobs(2) είναι ελεύθερα
          if (widget.isGuest && i != 0 && i != 2) {
            _showGuestLoginPrompt(context);
            return;
          }
          setState(() => _index = i);
        },
      );
    }

    final userDocStream = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots();

    final latestJobStream = FirebaseFirestore.instance
        .collection('job_posts')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots();

    // ✅ UNREAD MESSAGES badge stream (SOURCE OF TRUTH: users/{uid}/inbox)
    // δείξε badge αν υπάρχει έστω 1 inbox doc με unreadCount > 0
    final unreadInboxStream = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('inbox')
        .where('hidden', isEqualTo: false)
        .where('unreadCount', isGreaterThan: 0)
        .snapshots();

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: userDocStream,
      builder: (context, userSnap) {
        final userData = userSnap.data?.data() ?? {};
        final lastSeen = userData['lastSeenJobPostsAt'];
        final lastSeenTs = lastSeen is Timestamp ? lastSeen : null;

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: latestJobStream,
          builder: (context, jobSnap) {
            bool showJobsBadge = false;

            if (jobSnap.hasData && jobSnap.data!.docs.isNotEmpty) {
              final doc = jobSnap.data!.docs.first;
              final data = doc.data();

              final createdAt = data['createdAt'];
              final createdAtTs = createdAt is Timestamp ? createdAt : null;

              final createdBy = (data['createdBy'] ?? '').toString().trim();

              // ✅ Badge αν υπάρχει νεότερη αγγελία από lastSeen και δεν είναι δική σου
              if (createdAtTs != null) {
                if (lastSeenTs == null) {
                  showJobsBadge = createdBy.isNotEmpty && createdBy != uid;
                } else {
                  showJobsBadge =
                      createdAtTs.toDate().isAfter(lastSeenTs.toDate()) &&
                      createdBy != uid;
                }
              }
            }

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: unreadInboxStream,
              builder: (context, unreadSnap) {
                int totalUnread = 0;
                if (unreadSnap.hasData) {
                  for (final doc in unreadSnap.data!.docs) {
                    totalUnread += (doc.data()['unreadCount'] as int? ?? 0);
                  }
                }

                return _baseScaffold(
                  context,
                  l10n: l10n,
                  titles: titles,
                  showJobsBadge: showJobsBadge,
                  totalUnread: totalUnread,
                  onSelect: (i) async {
                    setState(() => _index = i);

                    if (i == 2) {
                      // Jobs tab -> σβήνει badge
                      await _markJobsSeen();
                    }
                    // Messages badge σβήνει όταν ανοίξεις συγκεκριμένο chat (repo.markSeen)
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
    required AppLocalizations l10n,
    required List<String> titles,
    required bool showJobsBadge,
    required int totalUnread,
    required ValueChanged<int> onSelect,
  }) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _touch(),
      onPointerMove: (_) => _touch(),
      onPointerSignal: (_) => _touch(),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2A7B9B), Color(0xFF57C785)],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          body: Column(
            children: [
              if (widget.isGuest)
                Material(
                  color: Colors.orange[800],
                  child: InkWell(
                    onTap: () async {
                      await FirebaseAuth.instance.signOut();
                    },
                    child: const SizedBox(
                      width: double.infinity,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        child: Text(
                          'Περιηγείσαι ως επισκέπτης — Πάτα εδώ για σύνδεση / εγγραφή',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(child: _pages[_index]),
            ],
          ),
          bottomNavigationBar: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0x99000000),
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                ),
                child: NavigationBar(
                  backgroundColor: Colors.transparent,
                  selectedIndex: _index,
                  onDestinationSelected: onSelect,
                  destinations: [
                    NavigationDestination(
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home),
                      label: l10n.home,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.person_outline),
                      selectedIcon: const Icon(Icons.person),
                      label: l10n.profile,
                    ),

                    // ✅ Jobs badge
                    NavigationDestination(
                      icon: _badgeIcon(
                        icon: Icons.work_outline,
                        selectedIcon: Icons.work,
                        selected: _index == 2,
                        count: showJobsBadge ? 1 : 0,
                      ),
                      selectedIcon: _badgeIcon(
                        icon: Icons.work_outline,
                        selectedIcon: Icons.work,
                        selected: true,
                        count: showJobsBadge ? 1 : 0,
                      ),
                      label: l10n.jobs,
                    ),

                    // ✅ Messages badge με αριθμό unread
                    NavigationDestination(
                      icon: _badgeIcon(
                        icon: Icons.chat_bubble_outline,
                        selectedIcon: Icons.chat_bubble,
                        selected: _index == 3,
                        count: totalUnread,
                      ),
                      selectedIcon: _badgeIcon(
                        icon: Icons.chat_bubble_outline,
                        selectedIcon: Icons.chat_bubble,
                        selected: true,
                        count: totalUnread,
                      ),
                      label: l10n.chat,
                    ),

                    NavigationDestination(
                      icon: const Icon(Icons.map_outlined),
                      selectedIcon: const Icon(Icons.map),
                      label: l10n.mapTitle,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
