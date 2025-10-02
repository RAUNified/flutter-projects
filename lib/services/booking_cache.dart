/// Simple in-memory cache / store for booking & court lists.
/// Cleared whenever the authenticated user changes to avoid data leakage.
class BookingCache {
  static List<dynamic> bookings = [];
  static List<dynamic> ownerCourts = [];

  static void clear() {
    bookings = [];
    ownerCourts = [];
  }
}
