import 'api_service.dart';
import 'booking_cache.dart';
import 'api_constants.dart';

enum BookingScope { ownerAll, ownerPending, customerAll, customerHistory }

class BookingFetchResult {
  final List<dynamic> bookings;
  final int? statusCode;
  final String? error;
  BookingFetchResult.success(this.bookings)
      : statusCode = 200,
        error = null;
  BookingFetchResult.error(this.statusCode, this.error) : bookings = const [];
  bool get isError => error != null;
}

class BookingRepository {
  static final Map<BookingScope, List<dynamic>> _scoped = {};
  static final Set<BookingScope> _lastErrorScopes = {};

  static void clearAll() {
    _scoped.clear();
    _lastErrorScopes.clear();
    BookingCache.clear();
  }

  static List<dynamic> getCached(BookingScope scope) => _scoped[scope] ?? [];
  static bool suppressed(BookingScope scope) => _lastErrorScopes.contains(scope);

  static Future<BookingFetchResult> fetch({
    required BookingScope scope,
    required int? ownerId,
    required String? customerEmail,
    List<int>? ownedCourtIds,
  }) async {
    try {
      List<dynamic> data = [];
      switch (scope) {
        case BookingScope.ownerAll:
          if (ownerId == null) return BookingFetchResult.error(400, 'Missing owner id');
          // Use getAllBookings with ownerId filter
          data = await ApiService.getAllBookings(ownerId: ownerId);
          break;
        case BookingScope.ownerPending:
          if (ownerId == null) return BookingFetchResult.error(400, 'Missing owner id');
          // Use getAllBookings with ownerId and pendingOnly filters
          data = await ApiService.getAllBookings(ownerId: ownerId, pendingOnly: true);
          break;
        case BookingScope.customerAll:
          if (customerEmail == null) return BookingFetchResult.error(400, 'Missing customer email');
          // Try customer email first, then fallback to phone
          try {
            data = await ApiService.getAllBookings(customerEmail: customerEmail);
          } catch (e) {
            // Fallback to phone if email fails
            final phone = ApiConstants.currentUserPhone;
            data = await ApiService.getAllBookings(customerPhone: phone);
          }
          break;
        case BookingScope.customerHistory:
          if (customerEmail == null) return BookingFetchResult.error(400, 'Missing customer email');
          // Same as customerAll for now - could be enhanced with additional filters
          try {
            data = await ApiService.getAllBookings(customerEmail: customerEmail);
          } catch (e) {
            // Fallback to phone if email fails
            final phone = ApiConstants.currentUserPhone;
            data = await ApiService.getAllBookings(customerPhone: phone);
          }
          break;
      }
      _scoped[scope] = data;
      _lastErrorScopes.remove(scope);
      BookingCache.bookings = data; // general cache snapshot
      return BookingFetchResult.success(data);
    } catch (e) {
      final msg = e.toString();
      int? status;
      if (msg.contains('400')) {
        status = 400;
      } else if (msg.contains('410')) {
        status = 410;
      }
      if (status == 400 || status == 410) {
        _lastErrorScopes.add(scope);
        _scoped.remove(scope); // prevent showing stale
      }
      return BookingFetchResult.error(status, msg);
    }
  }
}
