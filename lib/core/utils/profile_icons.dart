import 'package:flutter/material.dart';

IconData jobIcon(String job) {
  final j = job.toLowerCase();

  if (j.contains('developer') || j.contains('engineer') || j.contains('it')) {
    return Icons.computer;
  }
  if (j.contains('designer')) return Icons.palette;
  if (j.contains('doctor') || j.contains('nurse') || j.contains('pharmac')) {
    return Icons.medical_services;
  }
  if (j.contains('teacher') || j.contains('professor') || j.contains('tutor')) {
    return Icons.school;
  }
  if (j.contains('chef') ||
      j.contains('cook') ||
      j.contains('barista') ||
      j.contains('waiter')) {
    return Icons.restaurant;
  }
  if (j.contains('driver') ||
      j.contains('delivery') ||
      j.contains('logistics')) {
    return Icons.local_shipping;
  }
  if (j.contains('electrician') ||
      j.contains('plumber') ||
      j.contains('mechanic') ||
      j.contains('construction')) {
    return Icons.handyman;
  }
  if (j.contains('accountant') ||
      j.contains('financial') ||
      j.contains('banker')) {
    return Icons.account_balance;
  }
  if (j.contains('marketing') ||
      j.contains('sales') ||
      j.contains('recruiter')) {
    return Icons.campaign;
  }
  if (j.contains('photographer') || j.contains('videographer')) {
    return Icons.photo_camera;
  }
  if (j.contains('musician') || j.contains('actor')) {
    return Icons.theater_comedy;
  }

  return Icons.work_outline;
}

IconData genderIcon(String? gender) {
  switch (gender) {
    case 'male':
      return Icons.male;
    case 'female':
      return Icons.female;
    case 'other':
      return Icons.transgender;
    default:
      return Icons.person_outline;
  }
}
