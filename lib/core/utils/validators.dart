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

  static FormFieldValidator<String> password(BuildContext context) {
    return (value) {
      final l10n = AppLocalizations.of(context)!;
      final v = (value ?? '');
      if (v.isEmpty) return l10n.errPasswordRequired;
      if (v.length < 8) return l10n.errPasswordMin6;
      // Require at least one letter and one digit. Whitespace is allowed
      // but not the entire content (avoid all-spaces passwords).
      final hasLetter = RegExp(r'[A-Za-zΑ-Ωα-ω]').hasMatch(v);
      final hasDigit = RegExp(r'\d').hasMatch(v);
      if (!hasLetter || !hasDigit) return l10n.errPasswordMin6;
      if (v.trim().isEmpty) return l10n.errPasswordMin6;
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
