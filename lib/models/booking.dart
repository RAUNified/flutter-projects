class Booking {
  final int bookingId;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String courtName;
  final int courtId;
  final String bookingDate;
  final TimeSlot timeSlot;
  final int duration; // in minutes
  final double totalAmount;
  final String bookingStatus; // PENDING, CONFIRMED, REJECTED, CANCELLED
  final String? paymentScreenshotUrl;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? rejectionReason;
  final String? acceptanceReason;

  Booking({
    required this.bookingId,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    required this.courtName,
    required this.courtId,
    required this.bookingDate,
    required this.timeSlot,
    required this.duration,
    required this.totalAmount,
    required this.bookingStatus,
    this.paymentScreenshotUrl,
    this.notes,
    required this.createdAt,
    this.updatedAt,
    this.rejectionReason,
    this.acceptanceReason,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      bookingId: json['bookingId'] ?? json['id'] ?? 0,
      customerName: json['customerName'] ?? '',
      customerPhone: json['customerPhone'] ?? '',
      customerEmail: json['customerEmail'] ?? '',
      courtName: json['courtName'] ?? '',
      courtId: json['courtId'] ?? 0,
      bookingDate: json['bookingDate'] ?? json['date'] ?? '',
      timeSlot: TimeSlot.fromJson(json['timeSlot'] ?? {}),
      duration: json['duration'] ?? 60,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      bookingStatus: json['bookingStatus'] ?? json['status'] ?? 'PENDING',
      paymentScreenshotUrl: json['paymentScreenshotUrl'],
      notes: json['notes'],
      createdAt: json['createdAt'] != null 
          ? DateTime.tryParse(json['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null 
          ? DateTime.tryParse(json['updatedAt'])
          : null,
      rejectionReason: json['rejectionReason'],
      acceptanceReason: json['acceptanceReason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookingId': bookingId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerEmail': customerEmail,
      'courtName': courtName,
      'courtId': courtId,
      'bookingDate': bookingDate,
      'timeSlot': timeSlot.toJson(),
      'duration': duration,
      'totalAmount': totalAmount,
      'bookingStatus': bookingStatus,
      'paymentScreenshotUrl': paymentScreenshotUrl,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'rejectionReason': rejectionReason,
      'acceptanceReason': acceptanceReason,
    };
  }

  bool get isPending => bookingStatus.toUpperCase() == 'PENDING';
  bool get isConfirmed => bookingStatus.toUpperCase() == 'CONFIRMED';
  bool get isRejected => bookingStatus.toUpperCase() == 'REJECTED' || bookingStatus.toUpperCase() == 'CANCELLED';

  String get statusDisplay {
    switch (bookingStatus.toUpperCase()) {
      case 'PENDING':
        return 'Pending Approval';
      case 'CONFIRMED':
        return 'Confirmed';
      case 'REJECTED':
        return 'Rejected';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return bookingStatus;
    }
  }

  String get formattedTimeSlot {
    return '${timeSlot.startTime} - ${timeSlot.endTime}';
  }

  String get formattedAmount {
    return 'Rs. ${totalAmount.toStringAsFixed(0)}';
  }
}

class TimeSlot {
  final String startTime;
  final String endTime;

  TimeSlot({
    required this.startTime,
    required this.endTime,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      startTime: json['start'] ?? json['startTime'] ?? '',
      endTime: json['end'] ?? json['endTime'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'start': startTime,
      'end': endTime,
    };
  }

  @override
  String toString() {
    return '$startTime - $endTime';
  }
}
