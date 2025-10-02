import 'package:flutter/material.dart';

class NotificationService {
  
  // Show enhanced status notification dialog
  static void showStatusNotification({
    required BuildContext context,
    required String title,
    required String message,
    required IconData icon,
    required Color color,
    String? actionDescription,
    String? nextSteps,
    String? customerAction,
    VoidCallback? onDismiss,
    VoidCallback? onAction,
    String actionLabel = 'Got it!',
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          contentPadding: EdgeInsets.zero,
          content: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [color.withOpacity(0.1), Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Status Icon and Title
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Icon(
                    icon,
                    size: 48,
                    color: color,
                  ),
                ),
                const SizedBox(height: 16),
                
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                // Action Description
                if (actionDescription != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      actionDescription,
                      style: TextStyle(
                        fontSize: 14,
                        color: color.withOpacity(0.8),
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                
                // Next Steps
                if (nextSteps != null) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Next Steps:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    nextSteps,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                
                // Customer Action Required
                if (customerAction != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: Colors.orange,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            customerAction,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.orange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                const SizedBox(height: 20),
                
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onDismiss?.call();
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Dismiss',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onAction?.call();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          actionLabel,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Show booking confirmation notification
  static void showBookingConfirmed({
    required BuildContext context,
    required String courtName,
    required String bookingId,
    required String date,
    VoidCallback? onDismiss,
  }) {
    showStatusNotification(
      context: context,
      title: 'Booking Confirmed!',
      message: 'Your booking has been ACCEPTED by the owner!',
      icon: Icons.check_circle,
      color: Colors.green,
      actionDescription: 'Your booking (#$bookingId) for $courtName on $date has been accepted by the owner',
      nextSteps: 'Please arrive 15 minutes before your booking time',
      customerAction: 'Please arrive 15 minutes early and bring a valid ID',
      onDismiss: onDismiss,
    );
  }

  // Show booking rejection notification
  static void showBookingRejected({
    required BuildContext context,
    required String courtName,
    required String bookingId,
    required String date,
    String? reason,
    VoidCallback? onDismiss,
  }) {
    showStatusNotification(
      context: context,
      title: '❌ Booking Declined',
      message: 'Your booking has been REJECTED by the owner',
      icon: Icons.cancel,
      color: Colors.red,
      actionDescription: 'Your booking (#$bookingId) for $courtName on $date has been declined by the owner${reason != null ? '\n\nReason: $reason' : ''}',
      nextSteps: 'You can book another time slot or contact the owner for alternatives',
      customerAction: 'Please select a different time slot or contact support',
      onDismiss: onDismiss,
    );
  }

  // Show booking submitted notification
  static void showBookingSubmitted({
    required BuildContext context,
    VoidCallback? onViewHistory,
    VoidCallback? onGoHome,
  }) {
    showStatusNotification(
      context: context,
      title: '🎉 Booking Submitted!',
      message: 'Your booking has been submitted successfully and is now awaiting owner approval.',
      icon: Icons.check_circle,
      color: Colors.green,
      nextSteps: '• Check your booking history for status updates\n• You will receive a notification when owner responds\n• Keep your phone accessible for any updates',
      customerAction: 'Status: PENDING - You will be notified when the owner responds',
      actionLabel: 'View History',
      onAction: onViewHistory,
      onDismiss: onGoHome,
    );
  }

  // Show simple snackbar notification
  static void showSnackbar({
    required BuildContext context,
    required String message,
    Color backgroundColor = Colors.blue,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: duration,
        action: actionLabel != null && onAction != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: Colors.white,
                onPressed: onAction,
              )
            : null,
      ),
    );
  }
}
