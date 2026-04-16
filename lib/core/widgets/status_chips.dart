import 'package:flutter/material.dart';

class StatusChips extends StatelessWidget {
  final Map<String, dynamic>? status;

  const StatusChips({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    if (status == null) return const SizedBox.shrink();

    final privacy = (status!['privacy'] ?? 'open').toString();
    final openToWork = status!['openToWork'] == true;
    final newInCity = status!['newInCityJobMarket'] == true;
    final hiring = status!['hiring'] == true;
    final openToopportunities = status!['openToOpportunities'] == true;

    final chips = <Widget>[];

    chips.add(
      Chip(
        label: Text(privacy == 'private' ? '🔒 Ιδιωτικός/ή' : '🌍 Ανοιχτός/ή'),
      ),
    );

    if (openToWork) {
      chips.add(const Chip(label: Text('🔍 Open to work')));
    }

    if (openToopportunities) {
      chips.add(const Chip(label: Text('🚀 Open to opportunities')));
    }

    if (newInCity) {
      chips.add(const Chip(label: Text('🧭 Νέος/α στην πόλη')));
    }

    if (hiring) {
      chips.add(const Chip(label: Text('📢 Hiring')));
    }

    return Wrap(spacing: 8, runSpacing: 6, children: chips);
  }
}
