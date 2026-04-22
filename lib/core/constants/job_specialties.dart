const Map<String, List<String>> kJobSpecialties = {
  'Doctor': [
    'General Practitioner', 'Cardiologist', 'Dermatologist', 'Endocrinologist',
    'Gastroenterologist', 'Neurologist', 'Oncologist', 'Ophthalmologist',
    'Orthopedic Surgeon', 'Pediatrician', 'Psychiatrist', 'Pulmonologist',
    'Radiologist', 'Rheumatologist', 'Surgeon', 'Urologist',
    'ENT Specialist', 'Anesthesiologist', 'Nephrologist', 'Hematologist',
    'Emergency Medicine', 'Internal Medicine', 'Allergist', 'Geriatrician',
    'Infectious Disease', 'Gynecologist', 'Obstetrician', 'Neonatologist',
    'Sports Medicine', 'Plastic Surgeon',
  ],
  'Nurse': [
    'ICU / Critical Care', 'Emergency / ER', 'Pediatric', 'Neonatal',
    'Surgical', 'Oncology', 'Psychiatric', 'Community Health',
    'Midwifery', 'Anesthesia', 'Orthopedic', 'Cardiology',
    'Home Care', 'Geriatric',
  ],
  'Dentist': [
    'General Dentistry', 'Orthodontics', 'Endodontics', 'Periodontics',
    'Oral Surgery', 'Prosthodontics', 'Pediatric Dentistry', 'Cosmetic Dentistry',
  ],
  'Psychologist': [
    'Clinical', 'Counseling', 'Educational', 'Organizational',
    'Forensic', 'Sports', 'Neuropsychology', 'Child & Adolescent',
    'Cognitive-Behavioral (CBT)', 'Family Therapy',
  ],
  'Lawyer': [
    'Criminal Law', 'Civil Law', 'Corporate Law', 'Family Law',
    'Labor Law', 'Real Estate Law', 'Tax Law', 'Intellectual Property',
    'Immigration Law', 'Constitutional Law', 'Administrative Law',
    'International Law', 'Bankruptcy Law', 'Environmental Law',
  ],
  'Pharmacist': [
    'Community / Retail', 'Hospital / Clinical', 'Industrial',
    'Research', 'Regulatory Affairs', 'Oncology', 'Pediatric',
  ],
  'Physiotherapist': [
    'Sports', 'Neurological', 'Orthopedic', 'Pediatric',
    'Geriatric', 'Cardiopulmonary', 'Aquatic', 'Manual Therapy',
  ],
  'Teacher': [
    'Mathematics', 'Physics', 'Chemistry', 'Biology',
    'Language / Literature', 'History', 'Geography', 'Computer Science',
    'Physical Education', 'Art', 'Music', 'Primary / Elementary',
    'Special Education', 'English as a Second Language',
  ],
  'Professor': [
    'Mathematics', 'Physics', 'Chemistry', 'Biology', 'Medicine',
    'Law', 'Economics', 'Computer Science', 'Engineering',
    'History', 'Philosophy', 'Literature', 'Psychology', 'Sociology',
    'Political Science', 'Architecture', 'Arts',
  ],
  'Architect': [
    'Urban Planning', 'Interior Architecture', 'Landscape Architecture',
    'Sustainable / Green Design', 'Residential', 'Commercial',
    'Heritage / Restoration', 'Industrial',
  ],
  'Accountant': [
    'Tax', 'Audit', 'Financial Reporting', 'Management Accounting',
    'Forensic Accounting', 'Cost Accounting', 'Public Accounting',
  ],
  'Financial Analyst': [
    'Investment', 'Risk Management', 'Portfolio Management',
    'Corporate Finance', 'Credit Analysis', 'Equity Research', 'FX / Trading',
  ],
  'Software Engineer': [
    'Backend', 'Frontend', 'Full Stack', 'Mobile',
    'Embedded Systems', 'AI / Machine Learning', 'DevOps', 'Security',
    'Blockchain', 'Game Development', 'Data Engineering',
  ],
  'Consultant': [
    'Business Strategy', 'IT', 'Marketing', 'HR',
    'Legal', 'Financial', 'Environmental', 'Management', 'Operations',
  ],
  'Journalist': [
    'Print / Newspaper', 'TV / Broadcast', 'Radio',
    'Digital / Online', 'Photojournalism', 'Investigative',
    'Sports', 'Political', 'Entertainment',
  ],
  'Photographer': [
    'Wedding', 'Portrait', 'Commercial', 'Fashion',
    'Sports', 'News / Press', 'Wildlife / Nature', 'Architecture',
    'Food', 'Travel',
  ],
  'Musician': [
    'Classical', 'Rock / Pop', 'Jazz', 'Electronic',
    'Folk / Traditional', 'Film Score', 'Singer', 'Composer',
  ],
  'Chef': [
    'Greek Cuisine', 'Italian Cuisine', 'French Cuisine', 'Asian Cuisine',
    'Mediterranean', 'Pastry / Bakery', 'Molecular Gastronomy', 'Vegan / Plant-based',
    'BBQ / Grill', 'Seafood',
  ],
  'Personal Trainer': [
    'Strength Training', 'Cardio', 'Yoga', 'Pilates',
    'CrossFit', 'Swimming', 'Martial Arts', 'Functional Training',
    'Rehabilitation', 'Weight Loss',
  ],
  'Fitness Coach': [
    'Strength Training', 'Cardio', 'Yoga', 'Pilates',
    'CrossFit', 'Swimming', 'Martial Arts', 'Group Classes',
  ],
  'Translator': [
    'Legal', 'Medical', 'Technical', 'Literary',
    'Conference Interpreting', 'Subtitling', 'Localization',
  ],
  'Veterinarian': [
    'Small Animals', 'Large Animals / Livestock', 'Exotic Animals',
    'Surgery', 'Dermatology', 'Oncology', 'Dentistry', 'Emergency',
  ],
  'Actor': [
    'Film', 'Theater / Stage', 'Television', 'Voice Acting',
    'Commercial', 'Musical Theater',
  ],
  'Security': [
    'Bodyguard / VIP', 'Building / Facility', 'Event Security',
    'Cybersecurity', 'Private Investigator', 'K9 Handler',
  ],
  'Civil Engineer': [
    'Structural', 'Transportation / Roads', 'Hydraulic / Water',
    'Geotechnical', 'Environmental', 'Construction Management',
  ],
};

/// Returns true if the given job has a specialties list.
bool jobHasSpecialties(String job) => kJobSpecialties.containsKey(job);
