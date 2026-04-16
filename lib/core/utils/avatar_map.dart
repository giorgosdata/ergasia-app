/// Returns the asset path for a job+gender avatar.
/// Falls back to a generic avatar if not found.
String? avatarForJobGender(String job, String gender) {
  final key = '${_normalize(job)}_${_normalizeGender(gender)}';
  final path = _avatarMap[key];
  if (path != null) return path;
  // try opposite gender as fallback
  final alt = gender == 'male' ? 'female' : 'male';
  return _avatarMap['${_normalize(job)}_$alt'];
}

String _normalize(String v) =>
    v.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'_+'), '_').replaceAll(RegExp(r'^_|_$'), '');

String _normalizeGender(String v) {
  final g = v.trim().toLowerCase();
  if (g == 'male' || g == 'άνδρας') return 'male';
  if (g == 'female' || g == 'γυναίκα') return 'female';
  return g;
}

const _avatarMap = <String, String>{
  'software_engineer_male':      'assets/avatars/software_engineer_male.jpeg',
  'software_engineer_female':    'assets/avatars/software_engineer_female.jpeg',
  'mobile_developer_male':       'assets/avatars/mobile_developer_male.jpeg',
  'mobile_developer_female':     'assets/avatars/mobile_developer_female.jpeg',
  'web_developer_male':          'assets/avatars/web_developer_male.jpeg',
  'ui_ux_designer_male':         'assets/avatars/ui_ux_designer_male.jpeg',
  'ui_ux_designer_female':       'assets/avatars/ui_ux_designer_female.jpeg',
  'product_manager_male':        'assets/avatars/product_manager_male.jpeg',
  'product_manager_female':      'assets/avatars/product_manager_female.jpeg',
  'project_manager_male':        'assets/avatars/project_manager_male.jpeg',
  'project_manager_female':      'assets/avatars/project_manager_female.jpeg',
  'data_analyst_male':           'assets/avatars/data_analyst_male.jpeg',
  'data_analyst_female':         'assets/avatars/data_analyst_female.jpeg',
  'data_scientist_male':         'assets/avatars/data_scientist_male.jpeg',
  'data_scientist_female':       'assets/avatars/data_scientist_female.jpeg',
  'devops_engineer_male':        'assets/avatars/devops_engineer_male.jpeg',
  'devops_engineer_female':      'assets/avatars/devops_engineer_female.jpeg',
  'cybersecurity_specialist_male': 'assets/avatars/cybersecurity_specialist_male.jpeg',
  'qa_tester_male':              'assets/avatars/qa_tester_male.jpeg',
  'qa_tester_female':            'assets/avatars/qa_tester_female.jpeg',
  'it_support_male':             'assets/avatars/it_support_male.jpeg',
  'cloud_engineer_male':         'assets/avatars/cloud_engineer_male.jpeg',
  'cloud_engineer_female':       'assets/avatars/cloud_engineer_female.jpeg',
  'network_engineer_female':     'assets/avatars/network_engineer_female.jpeg',
  'doctor_male':                 'assets/avatars/doctor_male.jpeg',
  'nurse_male':                  'assets/avatars/nurse_male.jpeg',
  'nurse_female':                'assets/avatars/nurse_female.jpeg',
  'pharmacist_male':             'assets/avatars/pharmacist_male.jpeg',
  'dentist_male':                'assets/avatars/dentist_male.jpeg',
  'dentist_female':              'assets/avatars/dentist_female.jpeg',
  'veterinarian_male':           'assets/avatars/veterinarian_male.jpeg',
  'teacher_male':                'assets/avatars/teacher_male.jpeg',
  'teacher_female':              'assets/avatars/teacher_female.jpeg',
  'professor_male':              'assets/avatars/professor_male.jpeg',
  'translator_male':             'assets/avatars/translator_male.jpeg',
  'translator_female':           'assets/avatars/translator_female.jpeg',
  'writer_male':                 'assets/avatars/writer_male.jpeg',
  'writer_female':               'assets/avatars/writer_female.jpeg',
  'lawyer_male':                 'assets/avatars/lawyer_male.jpeg',
  'lawyer_female':               'assets/avatars/lawyer_female.jpeg',
  'financial_analyst_male':      'assets/avatars/financial_analyst_male.jpeg',
  'financial_analyst_female':    'assets/avatars/financial_analyst_female.jpeg',
  'real_estate_agent_male':      'assets/avatars/real_estate_agent_male.jpeg',
  'real_estate_agent_female':    'assets/avatars/real_estate_agent_female.jpeg',
  'hr_specialist_male':          'assets/avatars/hr_specialist_male.jpeg',
  'hr_specialist_female':        'assets/avatars/hr_specialist_female.jpeg',
  'recruiter_male':              'assets/avatars/recruiter_male.jpeg',
  'recruiter_female':            'assets/avatars/recruiter_female.jpeg',
  'sales_representative_male':   'assets/avatars/sales_representative_male.jpeg',
  'customer_support_male':       'assets/avatars/customer_support_male.jpeg',
  'customer_support_female':     'assets/avatars/customer_support_female.jpeg',
  'chef_male':                   'assets/avatars/chef_male.jpeg',
  'chef_female':                 'assets/avatars/chef_female.jpeg',
  'barista_male':                'assets/avatars/barista_male.jpeg',
  'barista_female':              'assets/avatars/barista_female.jpeg',
  'bartender_male':              'assets/avatars/bartender_male.jpeg',
  'bartender_female':            'assets/avatars/bartender_female.jpeg',
  'waiter_male':                 'assets/avatars/waiter_male.jpeg',
  'waiter_female':               'assets/avatars/waiter_female.jpeg',
  'tour_guide_male':             'assets/avatars/tour_guide_male.jpeg',
  'tour_guide_female':           'assets/avatars/tour_guide_female.jpeg',
  'electrician_male':            'assets/avatars/electrician_male.jpeg',
  'electrician_female':          'assets/avatars/electrician_female.jpeg',
  'plumber_male':                'assets/avatars/plumber_male.jpeg',
  'plumber_female':              'assets/avatars/plumber_female.jpeg',
  'carpenter_male':              'assets/avatars/carpenter_male.jpeg',
  'carpenter_female':            'assets/avatars/carpenter_female.jpeg',
  'mechanic_male':               'assets/avatars/mechanic_male.jpeg',
  'construction_worker_male':    'assets/avatars/construction_worker_male.jpeg',
  'construction_worker_female':  'assets/avatars/construction_worker_female.jpeg',
  'architect_male':              'assets/avatars/architect_male.jpeg',
  'architect_female':            'assets/avatars/architect_female.jpeg',
  'civil_engineer_male':         'assets/avatars/civil_engineer_male.jpeg',
  'painter_female':              'assets/avatars/painter_female.jpeg',
  'welder_male':                 'assets/avatars/welder_male.jpeg',
  'welder_female':               'assets/avatars/welder_female.jpeg',
  'delivery_rider_male':         'assets/avatars/delivery_rider_male.jpeg',
  'delivery_rider_female':       'assets/avatars/delivery_rider_female.jpeg',
  'warehouse_worker_male':       'assets/avatars/warehouse_worker_male.jpeg',
  'warehouse_worker_female':     'assets/avatars/warehouse_worker_female.jpeg',
  'logistics_coordinator_male':  'assets/avatars/logistics_coordinator_male.jpeg',
  'fitness_coach_male':          'assets/avatars/fitness_coach_male.jpeg',
  'fitness_coach_female':        'assets/avatars/fitness_coach_female.jpeg',
  'personal_trainer_male':       'assets/avatars/personal_trainer_male.jpeg',
  'personal_trainer_female':     'assets/avatars/personal_trainer_female.jpeg',
  'photographer_male':           'assets/avatars/photographer_male.jpeg',
  'photographer_female':         'assets/avatars/photographer_female.jpeg',
  'videographer_male':           'assets/avatars/videographer_male.jpeg',
  'videographer_female':         'assets/avatars/videographer_female.jpeg',
  'musician_male':               'assets/avatars/musician_male.jpeg',
  'musician_female':             'assets/avatars/musician_female.jpeg',
  'consultant_male':             'assets/avatars/consultant_male.jpeg',
  'consultant_female':           'assets/avatars/consultant_female.jpeg',
};
