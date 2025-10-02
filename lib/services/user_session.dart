class UserSession {
  static int? _currentUserId;
  static String? _currentUserPhone;
  static String? _currentUserEmail;
  static String? _currentUserName;
  
  // Getters
  static int get currentUserId => _currentUserId ?? 1; // Default fallback
  static String get currentUserPhone => _currentUserPhone ?? '9819006452'; // Default fallback
  static String? get currentUserEmail => _currentUserEmail;
  static String? get currentUserName => _currentUserName;
  
  // Setters
  static void setUser({
    required int userId,
    required String phone,
    String? email,
    String? name,
  }) {
    _currentUserId = userId;
    _currentUserPhone = phone;
    _currentUserEmail = email;
    _currentUserName = name;
  }
  
  // Check if user is logged in
  static bool get isLoggedIn => _currentUserId != null;
  
  // Clear session
  static void clearSession() {
    _currentUserId = null;
    _currentUserPhone = null;
    _currentUserEmail = null;
    _currentUserName = null;
  }
  
  // Get booking API endpoint for current user
  static String get userBookingsEndpoint {
    if (_currentUserId != null) {
      return '/v1/api/bookings/user/$_currentUserId';
    }
    return '/v1/api/bookings/customer/$currentUserPhone';
  }
}