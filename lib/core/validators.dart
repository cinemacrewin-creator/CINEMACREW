/// Local form validation used by the demo (no server round-trips).
abstract final class Validators {
  static final _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  static String? required(String? v, [String field = 'This field']) =>
      (v == null || v.trim().isEmpty) ? '$field is required' : null;

  static String? name(String? v) {
    if (v == null || v.trim().isEmpty) return 'Full name is required';
    if (v.trim().length < 3) return 'Enter your full name';
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    return _email.hasMatch(v.trim()) ? null : 'Enter a valid email address';
  }

  static String? mobile(String? v) {
    final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
    if (d.isEmpty) return 'Mobile number is required';
    final local = d.length == 12 && d.startsWith('91') ? d.substring(2) : d;
    return local.length == 10 ? null : 'Enter a 10-digit mobile number';
  }

  static String? emailOrMobile(String? v) {
    if (v == null || v.trim().isEmpty) return 'Enter your email or mobile number';
    return v.contains('@') ? email(v) : mobile(v);
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Use at least 6 characters';
    return null;
  }
}

const kIndianCities = [
  'Mumbai', 'Hyderabad', 'Chennai', 'Bengaluru', 'Kochi', 'Kolkata', 'New Delhi', 'Pune', 'Ahmedabad',
  'Chandigarh', 'Lucknow', 'Thiruvananthapuram', 'Jaipur', 'Goa', 'Visakhapatnam', 'Bhubaneswar', 'Guwahati',
  'Indore', 'Mysuru', 'Coimbatore',
];

const kLanguages = [
  'Hindi', 'English', 'Telugu', 'Tamil', 'Malayalam', 'Kannada', 'Bengali', 'Marathi', 'Gujarati', 'Punjabi',
  'Urdu', 'Odia', 'Assamese', 'Konkani',
];
