import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/features/profile/ui/user_profile_screen.dart';

class FindUsersScreen extends StatefulWidget {
  const FindUsersScreen({super.key});

  @override
  State<FindUsersScreen> createState() => _FindUsersScreenState();
}

class _FindUsersScreenState extends State<FindUsersScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _roleFilter = 'Όλοι'; // Όλοι, Εργαζόμενοι, Εργοδότες
  String _minRating = 'Όλα'; // Όλα, 3+, 4+, 4.5+
  String _filterCity = '';
  String _filterJob = '';

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _allUsers = [];
  List<String> _mySkills = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.toLowerCase());
    });
  }

  Future<void> _loadUsers() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    // Load my skills
    if (uid != null) {
      final myDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final myData = myDoc.data() ?? {};
      if (myData['skills'] is List) {
        _mySkills = List<String>.from(myData['skills'] as List);
      }
    }

    final snap = await FirebaseFirestore.instance
        .collection('users')
        .limit(50)
        .get();
    setState(() {
      _allUsers = snap.docs;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> get _filtered {
    return _allUsers.where((doc) {
      final u = doc.data();
      final name = (u['nickname'] ?? '').toString().toLowerCase();
      final job = (u['job'] ?? '').toString().toLowerCase();
      final role = (u['role'] ?? '').toString();
      final city = (u['city'] ?? '').toString().toLowerCase();
      final rating = (u['rating'] ?? 0.0).toDouble();

      if (_searchQuery.isNotEmpty &&
          !name.contains(_searchQuery) &&
          !job.contains(_searchQuery)) {
        return false;
      }

      if (_roleFilter == 'Εργαζόμενοι' && role == 'employer') return false;
      if (_roleFilter == 'Εργοδότες' && role != 'employer') return false;

      if (_filterCity.isNotEmpty &&
          !city.contains(_filterCity.toLowerCase())) {
        return false;
      }

      if (_filterJob.isNotEmpty && !job.contains(_filterJob.toLowerCase())) {
        return false;
      }

      if (_minRating == '3+' && rating < 3) return false;
      if (_minRating == '4+' && rating < 4) return false;
      if (_minRating == '4.5+' && rating < 4.5) return false;

      return true;
    }).toList();
  }

  Color _avatarColor(String name) {
    const colors = [
      Color(0xFFC8524A),
      Color(0xFF7C3AED),
      Color(0xFF16A34A),
      Color(0xFF2563EB),
      Color(0xFFDB2777),
    ];
    return colors[name.isEmpty ? 0 : name.codeUnitAt(0) % colors.length];
  }

  bool _hasMatch(List<String> userSkills) {
    if (_mySkills.isEmpty || userSkills.isEmpty) return false;
    return userSkills.any((s) => _mySkills.contains(s));
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        String tmpRole = _roleFilter;
        String tmpRating = _minRating;
        String tmpCity = _filterCity;
        String tmpJob = _filterJob;
        final cityCtrl = TextEditingController(text: _filterCity);
        final jobCtrl = TextEditingController(text: _filterJob);

        return StatefulBuilder(
          builder: (ctx, setSheet) {
            Widget chipRow(String title, List<String> options, String current,
                void Function(String) onTap) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: AppColors.sub,
                          letterSpacing: 1)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: options.map((o) {
                      final sel = o == current;
                      return GestureDetector(
                        onTap: () {
                          onTap(o);
                          setSheet(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: sel
                                ? AppColors.primary
                                : AppColors.bg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: sel
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: Text(
                            o,
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: sel ? Colors.white : AppColors.text,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );
            }

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Φίλτρα Χρηστών',
                    style: GoogleFonts.sora(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 16),
                  chipRow(
                    'ΡΟΛΟΣ',
                    ['Όλοι', 'Εργαζόμενοι', 'Εργοδότες'],
                    tmpRole,
                    (v) => tmpRole = v,
                  ),
                  const SizedBox(height: 14),
                  Text('ΕΠΑΓΓΕΛΜΑ',
                      style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: AppColors.sub,
                          letterSpacing: 1)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: jobCtrl,
                    decoration: const InputDecoration(
                      hintText: 'π.χ. Developer',
                    ),
                    onChanged: (v) => tmpJob = v,
                  ),
                  const SizedBox(height: 14),
                  Text('ΠΟΛΗ',
                      style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: AppColors.sub,
                          letterSpacing: 1)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: cityCtrl,
                    decoration: const InputDecoration(
                      hintText: 'π.χ. Αθήνα',
                    ),
                    onChanged: (v) => tmpCity = v,
                  ),
                  const SizedBox(height: 14),
                  chipRow(
                    'ΕΛΑΧΙΣΤΟ RATING',
                    ['Όλα', '3+', '4+', '4.5+'],
                    tmpRating,
                    (v) => tmpRating = v,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _roleFilter = 'Όλοι';
                              _minRating = 'Όλα';
                              _filterCity = '';
                              _filterJob = '';
                            });
                            Navigator.pop(ctx);
                          },
                          child: const Text('Καθαρισμός'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _roleFilter = tmpRole;
                              _minRating = tmpRating;
                              _filterCity = tmpCity;
                              _filterJob = tmpJob;
                            });
                            Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Εφαρμογή →'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(
          'Βρες Χρήστες',
          style: GoogleFonts.sora(
              fontWeight: FontWeight.w800, color: AppColors.text),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: AppColors.primary),
            onPressed: _showFilterSheet,
          ),
        ],
        backgroundColor: AppColors.surface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search, size: 20, color: AppColors.sub),
                hintText: 'Αναζήτηση ονόματος...',
              ),
            ),
          ),

          // Role filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: ['Όλοι', 'Εργαζόμενοι', 'Εργοδότες'].map((r) {
                final sel = r == _roleFilter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _roleFilter = r),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: sel ? AppColors.primary : AppColors.bg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: sel ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Text(
                        r,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: sel ? Colors.white : AppColors.sub,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Count
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Text(
                  '${filtered.length} χρήστες βρέθηκαν',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: AppColors.sub,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // List
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      return _userCard(filtered[i]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _userCard(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final u = doc.data();
    final name = (u['nickname'] ?? '').toString();
    final job = (u['job'] ?? '').toString();
    final city = (u['city'] ?? '').toString();
    final role = (u['role'] ?? '').toString();
    final isEmployer = role == 'employer';
    final rating = (u['rating'] ?? 0.0).toDouble();
    final skills = u['skills'] is List
        ? List<String>.from(u['skills'] as List)
        : <String>[];
    final hasMatch = _hasMatch(skills);

    final color = _avatarColor(name);
    final letter = name.isEmpty ? '?' : name[0].toUpperCase();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UserProfileScreen(userId: doc.id),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: const Border.fromBorderSide(
              BorderSide(color: AppColors.border, width: 1.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            Container(
              width: 48,
              height: 48,
              decoration:
                  BoxDecoration(color: color, shape: BoxShape.circle),
              child: Center(
                child: Text(
                  letter,
                  style: GoogleFonts.sora(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 19,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name.isEmpty ? 'Χρήστης' : name,
                          style: GoogleFonts.sora(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isEmployer)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.employerPrimary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Εταιρεία',
                            style: GoogleFonts.dmSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.employerPrimary,
                            ),
                          ),
                        ),
                      if (hasMatch && !isEmployer)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Match ✓',
                            style: GoogleFonts.dmSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.green,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [if (job.isNotEmpty) job, if (city.isNotEmpty) city]
                        .join(' · '),
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: AppColors.sub,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (skills.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        ...skills.take(3).map((s) => _chip(s)),
                        if (skills.length > 3)
                          _chip('+${skills.length - 3} more',
                              isMore: true),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  rating > 0 ? '★ ${rating.toStringAsFixed(1)}' : '★ —',
                  style: GoogleFonts.sora(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 20),
                const Icon(Icons.chevron_right,
                    size: 18, color: AppColors.sub),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, {bool isMore = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isMore ? AppColors.bg : AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isMore ? AppColors.border : AppColors.primary.withOpacity(0.2),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: isMore ? AppColors.sub : AppColors.primary,
        ),
      ),
    );
  }
}
