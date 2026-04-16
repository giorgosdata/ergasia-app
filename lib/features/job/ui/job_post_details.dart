import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class JobPostDetailsScreen extends StatelessWidget {
  final String postId;
  const JobPostDetailsScreen({super.key, required this.postId});

  String s(dynamic v) => (v ?? '').toString().trim();

  String typeLabel(String t) {
    final x = t.trim().toLowerCase();
    if (x == 'hiring') return '📢 Hiring';
    if (x == 'job_seek') return '🔍 Job Seeking';
    return '—';
  }

  String timeAgoFrom(Timestamp? ts) {
    if (ts == null) return '';
    final dt = ts.toDate();
    final diff = DateTime.now().difference(dt);

    if (diff.inMinutes < 1) return 'μόλις τώρα';
    if (diff.inMinutes < 60) return '${diff.inMinutes} λεπτά πριν';
    if (diff.inHours < 24) return '${diff.inHours} ώρες πριν';
    if (diff.inDays < 7) return '${diff.inDays} μέρες πριν';
    final weeks = (diff.inDays / 7).floor();
    if (weeks < 5) return '$weeks εβδομάδες πριν';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance.collection('job_posts').doc(postId);

    return Scaffold(
      appBar: AppBar(title: const Text('Αγγελία')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: ref.snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snap.hasData || !snap.data!.exists) {
            return const Center(child: Text('Η αγγελία δεν υπάρχει πλέον.'));
          }

          final p = snap.data!.data() ?? {};

          final title = s(p['title']);
          final desc = s(p['description']);
          final type = s(p['type']).toLowerCase();
          final authorName = s(p['authorName']);
          final company = s(p['company']);
          final city = s(p['city']);
          final country = s(p['country']);
          final createdAt = p['createdAt'] is Timestamp
              ? p['createdAt'] as Timestamp
              : null;

          final location = [
            if (city.isNotEmpty) city,
            if (country.isNotEmpty) country,
          ].join(', ');

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Type + date
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      typeLabel(type),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const Spacer(),
                  if (createdAt != null)
                    Text(
                      timeAgoFrom(createdAt),
                      style: TextStyle(color: Colors.black.withOpacity(0.6)),
                    ),
                ],
              ),

              const SizedBox(height: 14),

              Text(
                title.isEmpty ? '(No title)' : title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 10),

              if (authorName.isNotEmpty)
                Text(
                  'Από: $authorName',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.black.withOpacity(0.75),
                  ),
                ),

              if (type == 'hiring' && company.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.business, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        company,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ],

              if (location.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(location)),
                  ],
                ),
              ],

              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),

              Text(
                desc.isEmpty ? '—' : desc,
                style: const TextStyle(fontSize: 15.5, height: 1.35),
              ),
            ],
          );
        },
      ),
    );
  }
}
