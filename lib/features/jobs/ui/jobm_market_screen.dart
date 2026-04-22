import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mixalis_app/core/utils/flags.dart';
import 'package:mixalis_app/core/utils/profile_icons.dart';
import 'package:mixalis_app/features/chat/data/chat_repo.dart';
import 'package:mixalis_app/features/chat/ui/chat_room_screen.dart';
import 'package:mixalis_app/features/map/ui/map_screen.dart';
import 'package:mixalis_app/features/profile/ui/user_profile_screen.dart';
import 'package:mixalis_app/core/constants/cities.dart';
import 'package:mixalis_app/core/widgets/job_search_picker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedCountry;
  String? _selectedJob;
  String? _selectedCity;

  // ✅ Κρύβει ΜΟΝΟ το card "Profile ολοκληρωμένο" (UI-only)
  bool _hideCompletionCard = false;

  // -------------------- helpers --------------------
  String s(dynamic v) => (v ?? '').toString().trim();

  String normKey(String v) =>
      v.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  Map<String, dynamic> _asMap(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    return <String, dynamic>{};
  }

  String cleanName(String v) {
    final x = v.trim();
    if (x.isEmpty) return '';
    if (x.length <= 5) return x;
    return '${x.substring(0, 5)}•••';
  }

  // -------------------- distance helpers --------------------
  double _deg2rad(double deg) => deg * (pi / 180.0);

  double _distanceKm(double lat1, double lon1, double lat2, double lon2) {
    const earthRadiusKm = 6371.0;
    final dLat = _deg2rad(lat2 - lat1);
    final dLon = _deg2rad(lon2 - lon1);

    final a =
        (sin(dLat / 2) * sin(dLat / 2)) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            (sin(dLon / 2) * sin(dLon / 2));

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusKm * c;
  }

  String formatDistance(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    if (km < 10) return '${km.toStringAsFixed(1)} km';
    return '${km.round()} km';
  }

  // -------------------- profile completion --------------------
  int completionPercent(Map<String, dynamic> u) {
    final ageOk = (u['age'] is int) || int.tryParse(s(u['age'])) != null;
    final countryOk = s(u['country']).isNotEmpty;
    final jobOk = s(u['job']).isNotEmpty;

    int done = 0;
    if (ageOk) done++;
    if (countryOk) done++;
    if (jobOk) done++;

    return ((done / 3) * 100).round();
  }

  bool profileComplete(Map<String, dynamic> u) {
    final ageOk = (u['age'] is int) || int.tryParse(s(u['age'])) != null;
    final countryOk = s(u['country']).isNotEmpty;
    final jobOk = s(u['job']).isNotEmpty;
    return ageOk && countryOk && jobOk;
  }

  // -------------------- STATUS LINE + CTA --------------------
  String statusLineFrom(Map<String, dynamic>? st) {
    final m = st ?? {};

    final privacy = (m['privacy'] ?? 'open').toString();
    if (privacy == 'private') return '🔒 Ιδιωτικός/ή';

    final hiring = m['hiring'] == true;
    final openToWork = m['openToWork'] == true;
    final newInCity = m['newInCityJobMarket'] == true;

    if (hiring) return '📢 Ζήτηση προσωπικού';
    if (openToWork) return '🔍 Διαθέσιμος/η για δουλειά';
    if (newInCity) return '🧭 Νέος/α στην αγορά εργασίας';

    return '';
  }

  String ctaTextFromStatus(Map<String, dynamic>? st) {
    final m = st ?? {};
    final privacy = (m['privacy'] ?? 'open').toString();
    if (privacy == 'private') return 'Στείλε μήνυμα';

    final hiring = m['hiring'] == true;
    final openToWork = m['openToWork'] == true;
    final newInCity = m['newInCityJobMarket'] == true;

    if (hiring) return 'Ζήτηση προσωπικού';
    if (openToWork) return 'Ζήτηση δουλειάς';
    if (newInCity) return 'Νέος/α στην αγορά';

    return 'Στείλε μήνυμα';
  }

  // ✅ Language flag mapper
  String flagForLang(String l) {
    switch (l) {
      case 'Greek':
        return '🇬🇷';
      case 'English':
        return '🇬🇧';
      case 'Albanian':
        return '🇦🇱';
      case 'Arabic':
        return '🇸🇦';
      case 'Bulgarian':
        return '🇧🇬';
      case 'French':
        return '🇫🇷';
      case 'German':
        return '🇩🇪';
      case 'Italian':
        return '🇮🇹';
      case 'Romanian':
        return '🇷🇴';
      case 'Russian':
        return '🇷🇺';
      case 'Spanish':
        return '🇪🇸';
      case 'Turkish':
        return '🇹🇷';
      case 'Ukrainian':
        return '🇺🇦';
      case 'Syrian Arabic':
        return '🇸🇾';
      case 'Persian':
        return '🇮🇷';
      case 'Urdu':
        return '🇵🇰';
      default:
        return '🏳️';
    }
  }

  // ✅ Nice dropdown builder for filters
  Widget _filterDropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      style: const TextStyle(
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
        height: 1.15,
      ),
      dropdownColor: Colors.white,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: Colors.black.withOpacity(0.72),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.black.withOpacity(0.08)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.black.withOpacity(0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Colors.blue.withOpacity(0.35),
            width: 1.4,
          ),
        ),
      ),
      items: items,
      onChanged: onChanged,
    );
  }

  // -------------------- lists --------------------
  static const List<String> kCountries = [
    'Greece',
    'Germany',
    'United Kingdom',
    'United States',
    'France',
    'Italy',
    'Spain',
    'Portugal',
    'Netherlands',
    'Belgium',
    'Switzerland',
    'Austria',
    'Sweden',
    'Norway',
    'Denmark',
    'Finland',
    'Ireland',
    'Poland',
    'Czechia',
    'Slovakia',
    'Hungary',
    'Romania',
    'Bulgaria',
    'Serbia',
    'Croatia',
    'Slovenia',
    'Bosnia & Herzegovina',
    'North Macedonia',
    'Albania',
    'Turkey',
    'Cyprus',
    'Ukraine',
    'Georgia',
    'Israel',
    'United Arab Emirates',
    'Saudi Arabia',
    'Qatar',
    'Egypt',
    'Morocco',
    'South Africa',
    'India',
    'China',
    'Japan',
    'South Korea',
    'Thailand',
    'Vietnam',
    'Philippines',
    'Indonesia',
    'Malaysia',
    'Singapore',
    'Australia',
    'New Zealand',
    'Canada',
    'Mexico',
    'Brazil',
    'Argentina',
    'Chile',
  ];

  static const List<String> kJobs = [
    'Software Engineer',
    'Mobile Developer',
    'Web Developer',
    'UI/UX Designer',
    'Graphic Designer',
    'Product Manager',
    'Project Manager',
    'Data Analyst',
    'Data Scientist',
    'DevOps Engineer',
    'Cybersecurity Specialist',
    'QA Tester',
    'IT Support',
    'Network Engineer',
    'Cloud Engineer',
    'Doctor',
    'Nurse',
    'Pharmacist',
    'Dentist',
    'Physiotherapist',
    'Psychologist',
    'Veterinarian',
    'Teacher',
    'Professor',
    'Tutor',
    'Translator',
    'Writer',
    'Journalist',
    'Lawyer',
    'Accountant',
    'Financial Analyst',
    'Banker',
    'Real Estate Agent',
    'HR Specialist',
    'Recruiter',
    'Sales Representative',
    'Marketing Specialist',
    'Social Media Manager',
    'Customer Support',
    'Chef',
    'Cook',
    'Barista',
    'Bartender',
    'Waiter',
    'Hotel Receptionist',
    'Tour Guide',
    'Electrician',
    'Plumber',
    'Carpenter',
    'Mechanic',
    'Construction Worker',
    'Architect',
    'Civil Engineer',
    'Painter',
    'Welder',
    'Driver',
    'Delivery Rider',
    'Warehouse Worker',
    'Logistics Coordinator',
    'Fitness Coach',
    'Personal Trainer',
    'Athlete',
    'Photographer',
    'Videographer',
    'Musician',
    'Actor',
    'Entrepreneur',
    'Freelancer',
    'Consultant',
  ];

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    final repo = ChatRepo();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MapScreen()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .limit(200)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snap.data!.docs;

          // --- My data ---
          final myDoc = docs.where((d) => d.id == myUid).toList();
          final myData = myDoc.isNotEmpty
              ? myDoc.first.data()
              : <String, dynamic>{};

          final myPercent = completionPercent(myData);
          final myComplete = profileComplete(myData);
          final hideFromDb = myData['hideCompletionCard'] == true;

          // --- My location ---
          final myGeo = myData['geo'];
          double? myLat;
          double? myLng;
          if (myGeo is GeoPoint) {
            myLat = myGeo.latitude;
            myLng = myGeo.longitude;
          }

          // --- Others (only complete) ---
          final others = docs.where((d) => d.id != myUid).toList();
          final completeOthers = others
              .where((d) => profileComplete(d.data()))
              .toList();

          // --- Filters ---
          final users = completeOthers.where((doc) {
            final u = doc.data();
            final c = s(u['country']);
            final j = s(u['job']);

            final cKey = s(u['countryKey']).isNotEmpty
                ? s(u['countryKey'])
                : normKey(c);
            final jKey = s(u['jobKey']).isNotEmpty
                ? s(u['jobKey'])
                : normKey(j);

            final selectedCountryKey = _selectedCountry == null
                ? null
                : normKey(_selectedCountry!);
            final selectedJobKey = _selectedJob == null
                ? null
                : normKey(_selectedJob!);

            final city = normKey(s(u['city']));
            final selectedCityKey = _selectedCity == null
                ? null
                : normKey(_selectedCity!);

            final okCountry =
                selectedCountryKey == null || cKey == selectedCountryKey;
            final okJob = selectedJobKey == null || jKey == selectedJobKey;
            final okCity = selectedCityKey == null || city == selectedCityKey;

            return okCountry && okJob && okCity;
          }).toList();

          return Column(
            children: [
              // ✅ Profile completion card
              if (myPercent == 100 && !_hideCompletionCard && !hideFromDb)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                myComplete
                                    ? 'Profile ολοκληρωμένο ✅'
                                    : 'Profile completion: $myPercent%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Κρύψε αυτό το παράθυρο',
                              icon: const Icon(Icons.close),
                              onPressed: () async {
                                setState(() => _hideCompletionCard = true);
                                await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(myUid)
                                    .set({
                                      'hideCompletionCard': true,
                                    }, SetOptions(merge: true));
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: (myPercent.clamp(0, 100)) / 100.0,
                            minHeight: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // -------- Filters --------
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: _filterDropdown<String?>(
                        label: 'Περιοχή / Χώρα',
                        value: _selectedCountry,
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Όλες'),
                          ),
                          ...kCountries.map(
                            (c) => DropdownMenuItem<String?>(
                              value: c,
                              child: Text(c, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ],
                        onChanged: (v) => setState(() => _selectedCountry = v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _filterDropdown<String?>(
                        label: 'Επάγγελμα',
                        value: _selectedJob,
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Όλα'),
                          ),
                          ...kJobs.map(
                            (j) => DropdownMenuItem<String?>(
                              value: j,
                              child: Text(j, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ],
                        onChanged: (v) => setState(() => _selectedJob = v),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                child: JobSearchFormField(
                  initialValue: _selectedCity,
                  items: [...kCities]..sort(),
                  labelBuilder: (c) => c,
                  decoration: InputDecoration(
                    labelText: 'Πόλη',
                    labelStyle: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    suffixIcon: _selectedCity != null
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () =>
                                setState(() => _selectedCity = null),
                          )
                        : null,
                  ),
                  searchHint: 'Αναζήτηση πόλης…',
                  onChanged: (v) => setState(() => _selectedCity = v),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                child: Row(
                  children: [
                    if (_selectedCountry != null || _selectedJob != null || _selectedCity != null)
                      TextButton.icon(
                        onPressed: () => setState(() {
                          _selectedCountry = null;
                          _selectedJob = null;
                          _selectedCity = null;
                        }),
                        icon: const Icon(Icons.clear),
                        label: const Text('Καθαρισμός'),
                      ),
                    const Spacer(),
                    Text(
                      '${users.length} χρήστες',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // -------- List --------
              Expanded(
                child: users.isEmpty
                    ? const Center(
                        child: Text('Δεν βρέθηκαν χρήστες με αυτά τα φίλτρα.'),
                      )
                    : ListView.separated(
                        itemCount: users.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final doc = users[i];
                          final u = doc.data();
                          final uid = doc.id;

                          final st = _asMap(u['status']);
                          final statusLine = statusLineFrom(st);
                          final ctaText = ctaTextFromStatus(st);

                          final nicknameRaw = s(u['nickname']);
                          final nickname = cleanName(nicknameRaw);
                          final title = nickname.isNotEmpty ? nickname : 'User';

                          final age = s(u['age']);
                          final country = s(u['country']);
                          final city = s(u['city']);
                          final job = s(u['job']);
                          final gender = s(u['gender']);

                          final flag = countryToFlagEmoji(country);

                          final work = (u['work'] is Map)
                              ? Map<String, dynamic>.from(u['work'] as Map)
                              : {};
                          final company = s(work['company']);

                          final langs = (u['languages'] is List)
                              ? (u['languages'] as List)
                                    .map((e) => s(e))
                                    .where((x) => x.isNotEmpty && x.length > 2)
                                    .toList()
                              : <String>[];

                          final avatar = s(u['avatar']);

                          Widget buildAvatar() {
                            if (avatar.startsWith('assets/')) {
                              return CircleAvatar(
                                backgroundImage: AssetImage(avatar),
                              );
                            }
                            if (avatar.startsWith('http')) {
                              return CircleAvatar(
                                backgroundImage: NetworkImage(avatar),
                              );
                            }
                            return const CircleAvatar(
                              child: Icon(Icons.person),
                            );
                          }

                          // distance
                          String? distanceLabel;
                          if (myLat != null && myLng != null) {
                            final g = u['geo'];
                            if (g is GeoPoint) {
                              final km = _distanceKm(
                                myLat,
                                myLng,
                                g.latitude,
                                g.longitude,
                              );
                              distanceLabel = formatDistance(km);
                            }
                          }

                          final safeJobIcon = jobIcon(job);

                          final langsPretty = langs
                              .take(3)
                              .map((l) => '${flagForLang(l)} $l')
                              .join('  •  ');

                          return ListTile(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      UserProfileScreen(userId: uid),
                                ),
                              );
                            },
                            leading: buildAvatar(),
                            title: Row(
                              children: [
                                if (flag.isNotEmpty)
                                  Text(
                                    flag,
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(genderIcon(gender), size: 16),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  [
                                    if (age.isNotEmpty) age,
                                    if (distanceLabel != null)
                                      '📍 $distanceLabel',
                                  ].join(' · '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (statusLine.trim().isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    statusLine,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                                const SizedBox(height: 2),
                                if (job.isNotEmpty)
                                  Row(
                                    children: [
                                      Icon(safeJobIcon, size: 16),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          job,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                if (city.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      const Icon(Icons.location_city_outlined, size: 14),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          city,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (langsPretty.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      '🗣 $langsPretty',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (company.isNotEmpty)
                                  IconButton(
                                    icon: const Icon(Icons.business),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              UserProfileScreen(userId: uid),
                                        ),
                                      );
                                    },
                                  ),
                                SizedBox(
                                  height: 36,
                                  child: ElevatedButton(
                                    onPressed: myComplete
                                        ? () async {
                                            final chatId = await repo
                                                .getOrCreateChat(uid);
                                            if (!context.mounted) return;
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => ChatRoomScreen(
                                                  chatId: chatId,
                                                ),
                                              ),
                                            );
                                          }
                                        : null,
                                    child: Text(ctaText),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
