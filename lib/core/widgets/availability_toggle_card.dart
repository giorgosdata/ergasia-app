import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/services/availability_service.dart';

class AvailabilityToggleCard extends StatefulWidget {
  const AvailabilityToggleCard({
    super.key,
    required this.isAvailable,
    required this.availableUntilLabel,
  });

  final bool isAvailable;
  final String availableUntilLabel;

  @override
  State<AvailabilityToggleCard> createState() => _AvailabilityToggleCardState();
}

class _AvailabilityToggleCardState extends State<AvailabilityToggleCard> {
  bool _loading = false;

  Future<void> _toggle() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      await AvailabilityService.setAvailable(!widget.isAvailable);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Σφάλμα: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.isAvailable;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
      decoration: BoxDecoration(
        color: active ? AppColors.accent : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: active ? AppColors.primary : AppColors.border,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        child: Row(
          children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.border,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                active ? Icons.location_on : Icons.location_off_outlined,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Είμαι διαθέσιμος τώρα',
                    style: GoogleFonts.sora(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    active
                        ? 'Εμφανίζεσαι στον χάρτη · ${widget.availableUntilLabel}'
                        : 'Οι εργοδότες σε βλέπουν στον χάρτη',
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      color: active ? AppColors.primary : AppColors.sub,
                    ),
                  ),
                ],
              ),
            ),

            // Toggle
            _loading
                ? const SizedBox(
                    width: 36,
                    height: 20,
                    child: Center(
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                : Switch(
                    value: active,
                    onChanged: (_) => _toggle(),
                    activeColor: AppColors.primary,
                    activeTrackColor: AppColors.accent2,
                    inactiveThumbColor: AppColors.sub,
                    inactiveTrackColor: AppColors.border,
                  ),
          ],
        ),
      ),
    );
  }
}
