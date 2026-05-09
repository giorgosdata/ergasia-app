import 'package:flutter/material.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';

class Validators {
  // Conservative email regex (RFC-ish, good enough for UX).
  static final RegExp _emailRe = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$",
  );

  static FormFieldValidator<String> email(BuildContext context) {
    return (value) {
      final l10n = AppLocalizations.of(context)!;
      final v = (value ?? '').trim();
      if (v.isEmpty) return l10n.errEmailRequired;
      if (v.length > 254) return l10n.errEmailInvalid;
      if (!_emailRe.hasMatch(v)) return l10n.errEmailInvalid;
      return null;
    };
  }

  /// Lenient password validator for LOGIN.
  ///
  /// Only checks that the field is non-empty. Existing accounts may have
  /// passwords that pre-date the current strength rules, so we must not
  /// block them from signing in. Server-side Firebase Auth is the source
  /// of truth for whether the password is correct.
  static FormFieldValidator<String> password(BuildContext context) {
    return (value) {
      final l10n = AppLocalizations.of(context)!;
      if ((value ?? '').isEmpty) return l10n.errPasswordRequired;
      return null;
    };
  }

  /// Strict password validator for REGISTER and password change flows.
  ///
  /// Enforces the current strength rules: ≥ 8 characters, at least one
  /// letter, at least one digit, not all-whitespace. The error messages
  /// match the rule that actually failed, so users know what to fix.
  static FormFieldValidator<String> passwordStrong(BuildContext context) {
    return (value) {
      final isEl = Localizations.localeOf(context).languageCode == 'el';
      final l10n = AppLocalizations.of(context)!;
      final v = (value ?? '');
      if (v.isEmpty) return l10n.errPasswordRequired;
      if (v.length < 8) {
        return isEl
            ? 'Τουλάχιστον 8 χαρακτήρες'
            : 'At least 8 characters';
      }
      if (v.trim().isEmpty) {
        return isEl
            ? 'Ο κωδικός δεν μπορεί να είναι μόνο κενά'
            : 'Password cannot be only whitespace';
      }
      final hasLetter = RegExp(r'[A-Za-zΑ-Ωα-ω]').hasMatch(v);
      final hasDigit = RegExp(r'\d').hasMatch(v);
      if (!hasLetter) {
        return isEl
            ? 'Πρέπει να περιέχει τουλάχιστον ένα γράμμα'
            : 'Must contain at least one letter';
      }
      if (!hasDigit) {
        return isEl
            ? 'Πρέπει να περιέχει τουλάχιστον ένα ψηφίο'
            : 'Must contain at least one digit';
      }
      return null;
    };
  }

  static FormFieldValidator<String> requiredField(
    BuildContext context, {
    String? label,
  }) {
    return (value) {
      final l10n = AppLocalizations.of(context)!;
      final v = (value ?? '').trim();
      if (v.isEmpty) return l10n.errFieldRequired(label ?? '');
      return null;
    };
  }

  static FormFieldValidator<String> age(BuildContext context) {
    return (value) {
      final l10n = AppLocalizations.of(context)!;
      final v = (value ?? '').trim();
      if (v.isEmpty) return l10n.errAgeRequired;
      final n = int.tryParse(v);
      if (n == null) return l10n.errAgeMustBeNumber;
      if (n < 18) return l10n.errAge18plus;
      if (n > 99) return l10n.errAgeInvalid;
      return null;
    };
  }

  static FormFieldValidator<String> job(BuildContext context) =>
      requiredField(context, label: 'Job');

  static FormFieldValidator<String> country(BuildContext context) =>
      requiredField(context, label: 'Country');
}
