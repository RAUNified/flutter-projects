class BookingActionResponse {
  final int bookingId;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String courtName;
  final String previousStatus;
  final String newStatus;
  final String action;
  final String? reason;
  final DateTime actionTimestamp;
  final String message;
  final bool success;
  final MobileNotificationData? mobileData;

  BookingActionResponse({
    required this.bookingId,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    required this.courtName,
    required this.previousStatus,
    required this.newStatus,
    required this.action,
    this.reason,
    required this.actionTimestamp,
    required this.message,
    required this.success,
    this.mobileData,
  });

  factory BookingActionResponse.fromJson(Map<String, dynamic> json) {
    return BookingActionResponse(
      bookingId: json['bookingId'],
      customerName: json['customerName'],
      customerPhone: json['customerPhone'],
      customerEmail: json['customerEmail'],
      courtName: json['courtName'],
      previousStatus: json['previousStatus'],
      newStatus: json['newStatus'],
      action: json['action'],
      reason: json['reason'],
      actionTimestamp: DateTime.parse(json['actionTimestamp']),
      message: json['message'],
      success: json['success'],
      mobileData: json['mobileData'] != null 
          ? MobileNotificationData.fromJson(json['mobileData'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookingId': bookingId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerEmail': customerEmail,
      'courtName': courtName,
      'previousStatus': previousStatus,
      'newStatus': newStatus,
      'action': action,
      'reason': reason,
      'actionTimestamp': actionTimestamp.toIso8601String(),
      'message': message,
      'success': success,
      'mobileData': mobileData?.toJson(),
    };
  }
}

class MobileNotificationData {
  final String title;
  final String body;
  final String actionType;
  final String statusColor;
  final String statusIcon;
  final String actionDescription;
  final String formattedTimestamp;
  final String nextSteps;
  final bool requiresCustomerAction;
  final String customerActionRequired;

  MobileNotificationData({
    required this.title,
    required this.body,
    required this.actionType,
    required this.statusColor,
    required this.statusIcon,
    required this.actionDescription,
    required this.formattedTimestamp,
    required this.nextSteps,
    required this.requiresCustomerAction,
    required this.customerActionRequired,
  });

  factory MobileNotificationData.fromJson(Map<String, dynamic> json) {
    return MobileNotificationData(
      title: json['title'],
      body: json['body'],
      actionType: json['actionType'],
      statusColor: json['statusColor'],
      statusIcon: json['statusIcon'],
      actionDescription: json['actionDescription'],
      formattedTimestamp: json['formattedTimestamp'],
      nextSteps: json['nextSteps'],
      requiresCustomerAction: json['requiresCustomerAction'],
      customerActionRequired: json['customerActionRequired'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'body': body,
      'actionType': actionType,
      'statusColor': statusColor,
      'statusIcon': statusIcon,
      'actionDescription': actionDescription,
      'formattedTimestamp': formattedTimestamp,
      'nextSteps': nextSteps,
      'requiresCustomerAction': requiresCustomerAction,
      'customerActionRequired': customerActionRequired,
    };
  }
}
