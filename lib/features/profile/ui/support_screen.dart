import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  static const String supportEmail = 'support@repose.app'; // άλλαξέ το

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    Widget card({required Widget child}) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.16)),
        ),
        child: child,
      );
    }

    TextStyle titleStyle() => const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w900,
      color: Colors.white,
    );

    TextStyle bodyStyle() => TextStyle(
      fontSize: 13.5,
      height: 1.35,
      color: Colors.white.withOpacity(0.88),
      fontWeight: FontWeight.w600,
    );

    Future<void> copyEmail() async {
      await Clipboard.setData(const ClipboardData(text: supportEmail));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.copiedToClipboard)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(l10n.helpSupport),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
        children: [
          // ✅ Contact
          card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.support_agent, color: Colors.white),
                    const SizedBox(width: 10),
                    Text(l10n.supportTitle, style: titleStyle()),
                  ],
                ),
                const SizedBox(height: 10),
                Text(l10n.supportBody, style: bodyStyle()),
                const SizedBox(height: 12),

                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: copyEmail,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.14)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.email_outlined, color: Colors.white),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            supportEmail,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.tapToCopy,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ✅ Delete help
          card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.delete_forever, color: Colors.white),
                    const SizedBox(width: 10),
                    Text(l10n.supportDeleteHintTitle, style: titleStyle()),
                  ],
                ),
                const SizedBox(height: 10),
                Text(l10n.supportDeleteHintBody, style: bodyStyle()),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ✅ Privacy info
          card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.security, color: Colors.white),
                    const SizedBox(width: 10),
                    Text(l10n.supportPrivacyTitle, style: titleStyle()),
                  ],
                ),
                const SizedBox(height: 10),
                Text(l10n.supportPrivacyBody, style: bodyStyle()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}