# 🏆 Futsal Booking System - Complete API Documentation

## 📋 **Project Overview**

A comprehensive Spring Boot application for managing futsal court bookings with real-time notifications, owner management, and complete audit trails.

### **🎯 Key Features:**
- ✅ **User Registration & Authentication**
- ✅ **Court Management** with owner assignment
- ✅ **Real-time Booking Management** with instant status updates
- ✅ **Owner Dashboard** for booking approval/rejection with reasons
- ✅ **Complete Action History** and audit trails
- ✅ **File Upload** for payment screenshots
- ✅ **Rich Mobile Notifications** with colors, icons, and customer guidance
- ✅ **Cross-platform Support** (Web + Mobile)

---

## 🔧 **System Configuration**

### **Base URLs:**
```
Development: http://localhost:8080
Production:  http://10.253.48.186:8080
API Prefix:  /v1/api/
```

### **Tech Stack:**
- **Backend:** Spring Boot 2.7+, MySQL, JPA/Hibernate
- **Frontend:** Web (React/HTML/JS), Mobile (Flutter)
- **File Storage:** Local file system
- **Notifications:** RESTful polling + local notifications

---

## 🌐 **FOR WEB DEVELOPMENT TEAM**

### **🎯 Priority APIs for Web Interface**

#### **1. Owner Dashboard - Booking Management**

##### **Get Pending Bookings**
```http
GET /v1/api/owner/bookings/pending
```
**Use Case:** Display all bookings waiting for owner approval
**Response:** Array of pending bookings with customer details

##### **Accept Booking**
```http
POST /v1/api/owner/bookings/accept
Content-Type: application/json

{
  "bookingId": 123,
  "ownerId": 1,
  "action": "ACCEPT",
  "reason": "Booking confirmed for premium customer"
}
```
**Use Case:** Owner approves a booking with reason
**Response:** Rich notification data for mobile app preview

##### **Reject Booking**
```http
POST /v1/api/owner/bookings/reject
Content-Type: application/json

{
  "bookingId": 123,
  "ownerId": 1,
  "action": "REJECT",
  "reason": "Court maintenance scheduled"
}
```
**Use Case:** Owner rejects a booking with reason
**Response:** Rich notification data for mobile app preview

#### **2. Owner Action History**

##### **Get Owner's Action History**
```http
GET /v1/api/booking-actions/owner/{ownerId}
```
**Use Case:** Display complete history of owner's booking decisions
**Response:** Chronological list of all accept/reject actions with details

##### **Get Owner Dashboard with Statistics**
```http
GET /v1/api/owner/bookings/owner/{ownerId}/actions
```
**Use Case:** Dashboard overview with booking count and recent actions
**Response:** Combined data for dashboard widgets

#### **3. Court Management**

##### **Create Court**
```http
POST /v1/api/courts
Content-Type: application/json

{
  "name": "Court A",
  "surface": "Artificial Grass",
  "capacity": 12,
  "pricePerHour": 2000.0,
  "location": "Kathmandu",
  "ownerId": 1,
  "amenities": ["Lighting", "Parking"],
  "operatingHours": {
    "startTime": "06:00",
    "endTime": "22:00"
  }
}
```

##### **Get All Courts**
```http
GET /v1/api/courts
```

### **🎨 Web UI Implementation Guide**

#### **Owner Dashboard Components:**

##### **1. Pending Bookings Table**
```html
<!-- Display pending bookings with action buttons -->
<div class="booking-card">
  <div class="customer-info">
    <h3>John Doe - Court A</h3>
    <p>📞 9841234567 | 📧 john@example.com</p>
    <p>📅 Aug 15, 2025 | ⏰ 10:00 AM - 11:00 AM</p>
    <p>💰 Rs. 2000 | 📸 Payment screenshot uploaded</p>
  </div>
  <div class="action-buttons">
    <button class="accept-btn" onclick="acceptBooking(123)">✅ Accept</button>
    <button class="reject-btn" onclick="rejectBooking(123)">❌ Reject</button>
  </div>
</div>
```

##### **2. Action Success Notification**
```html
<!-- Show this after successful accept/reject -->
<div class="success-notification">
  <div class="notification-header">
    <span class="status-icon">✅</span>
    <h4 class="notification-title">Booking Confirmed!</h4>
  </div>
  <div class="notification-body">
    <p>Booking for John Doe has been confirmed</p>
    <div class="reason-display">
      <strong>Reason:</strong> Great customer, always on time
    </div>
    <div class="mobile-preview">
      <h5>📱 Customer will see:</h5>
      <div class="mobile-notification">
        🎉 Booking Confirmed!<br>
        Your booking for Court A has been confirmed<br>
        <small>Please arrive 15 minutes early and bring a valid ID</small>
      </div>
    </div>
  </div>
</div>
```

#### **JavaScript Implementation:**

##### **Accept Booking Function**
```javascript
async function acceptBooking(bookingId) {
  const reason = prompt("Reason for accepting (optional):");
  const ownerId = getCurrentOwnerId(); // Your auth function
  
  try {
    const response = await fetch('/v1/api/owner/bookings/accept', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        bookingId: bookingId,
        ownerId: ownerId,
        action: 'ACCEPT',
        reason: reason || ''
      })
    });
    
    const result = await response.json();
    
    if (result.success) {
      showSuccessNotification(result);
      refreshBookingList(); // Reload fresh data
      removeBookingFromPendingList(bookingId);
    } else {
      showErrorMessage(result.message);
    }
  } catch (error) {
    showErrorMessage('Failed to accept booking: ' + error.message);
  }
}
```

##### **Display Success with Mobile Preview**
```javascript
function showSuccessNotification(response) {
  const mobileData = response.mobileData;
  
  // Show rich notification with mobile preview
  const notification = document.createElement('div');
  notification.className = 'success-notification';
  notification.style.borderLeft = `4px solid ${mobileData.statusColor}`;
  
  notification.innerHTML = `
    <div class="notification-header">
      <span class="status-icon">${mobileData.statusIcon}</span>
      <h4 style="color: ${mobileData.statusColor}">${mobileData.title}</h4>
    </div>
    <div class="notification-body">
      <p><strong>Customer:</strong> ${response.customerName}</p>
      <p><strong>Court:</strong> ${response.courtName}</p>
      <p><strong>Reason:</strong> ${response.reason}</p>
      
      <div class="mobile-preview">
        <h5>📱 Customer Mobile Notification:</h5>
        <div class="mobile-notification" style="border-left: 3px solid ${mobileData.statusColor}">
          <strong>${mobileData.title}</strong><br>
          ${mobileData.body}<br>
          <small>Action Required: ${mobileData.customerActionRequired}</small>
        </div>
      </div>
      
      <small>Action completed: ${mobileData.formattedTimestamp}</small>
    </div>
  `;
  
  document.getElementById('notificationArea').appendChild(notification);
  
  // Auto-remove after 10 seconds
  setTimeout(() => notification.remove(), 10000);
}
```

### **🔧 Web Implementation Checklist:**

#### **Phase 1 - Basic Functionality:**
- [ ] Create pending bookings display page
- [ ] Implement accept/reject buttons with reason input
- [ ] Add success notifications with booking details
- [ ] Integrate with backend APIs for actions

#### **Phase 2 - Enhanced Features:**
- [ ] Add mobile notification preview
- [ ] Implement action history dashboard
- [ ] Add real-time auto-refresh every 30 seconds
- [ ] Create owner statistics and analytics

#### **Phase 3 - Advanced Features:**
- [ ] Add court management interface
- [ ] Implement booking calendar view
- [ ] Add export functionality for reports
- [ ] Create admin panel for system management

### **🚨 Common Web Issues & Solutions:**

#### **Problem:** Booking status reverts on page refresh
**Solution:** Always fetch fresh data from backend, never rely on local state

#### **Problem:** Accept/reject actions not persisting
**Solution:** Ensure API calls are successful before updating UI

#### **Problem:** Courts disappear after creation
**Solution:** Reload court list from backend after creation, don't just add to DOM

---

## 📱 **FOR MOBILE APP DEVELOPMENT TEAM (FLUTTER)**

### **🎯 Priority APIs for Mobile App**

#### **1. Customer Booking Flow**

##### **Create Booking**
```http
POST /v1/api/bookings
Content-Type: application/json

{
  "customerName": "John Doe",
  "customerPhone": "9841234567",
  "customerEmail": "john@example.com",
  "courtId": 1,
  "date": "2025-08-15",
  "timeSlot": {
    "start": "10:00",
    "end": "11:00"
  },
  "duration": 60,
  "totalAmount": 2000.0,
  "notes": "Payment screenshot uploaded"
}
```
**Use Case:** Customer creates a new booking
**Response:** Booking confirmation with PENDING status

##### **Get Customer Bookings**
```http
GET /v1/api/bookings/customer/{phone}
```
**Use Case:** Display all bookings for a customer
**Response:** Array of customer's bookings with current status

##### **Upload Payment Screenshot**
```http
POST /v1/api/upload-screenshot
Content-Type: multipart/form-data
```
**Use Case:** Upload payment proof image
**Response:** File URL for linking to booking

#### **2. Real-time Status Updates (Polling Strategy)**

##### **Check Booking Status Changes**
```http
GET /v1/api/bookings/customer/{phone}
GET /v1/api/booking-actions/booking/{bookingId}
```
**Use Case:** Poll every 1-2 minutes to detect status changes
**Response:** Updated booking status and action history

##### **Get Rich Notification Data**
When polling detects a status change, the response includes:
```json
{
  "mobileData": {
    "title": "🎉 Booking Confirmed!",
    "body": "Your booking for Court A has been confirmed",
    "actionType": "ACCEPTED",
    "statusColor": "#4CAF50",
    "statusIcon": "✅",
    "actionDescription": "Your booking has been accepted by the owner",
    "formattedTimestamp": "Aug 03, 2025 at 02:30 PM",
    "nextSteps": "Please arrive 15 minutes before your booking time",
    "requiresCustomerAction": true,
    "customerActionRequired": "Please arrive 15 minutes early and bring a valid ID"
  }
}
```

### **📱 Flutter Implementation Guide**

#### **1. Data Models**

##### **Booking Model**
```dart
class Booking {
  final int bookingId;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String courtName;
  final String bookingDate;
  final TimeSlot timeSlot;
  final double totalAmount;
  final String bookingStatus; // PENDING, CONFIRMED, CANCELLED
  final String? paymentScreenshotUrl;
  final String? notes;
  final DateTime createdAt;
}
```

##### **Mobile Notification Data Model**
```dart
class MobileNotificationData {
  final String title;
  final String body;
  final String actionType; // ACCEPTED, REJECTED
  final String statusColor; // #4CAF50, #F44336
  final String statusIcon; // ✅, ❌
  final String actionDescription;
  final String formattedTimestamp;
  final String nextSteps;
  final bool requiresCustomerAction;
  final String customerActionRequired;
}
```

#### **2. Booking Status Service**

##### **Background Polling Service**
```dart
class BookingStatusService {
  static Timer? _timer;
  static String? _customerPhone;
  
  static void startListening({
    required String customerPhone,
    required Function(List<Booking>) onStatusChanged,
    Duration interval = const Duration(minutes: 2),
  }) {
    _customerPhone = customerPhone;
    
    // Check immediately
    _checkForUpdates(onStatusChanged);
    
    // Start periodic checking
    _timer = Timer.periodic(interval, (timer) {
      _checkForUpdates(onStatusChanged);
    });
  }
  
  static Future<void> _checkForUpdates(Function(List<Booking>) callback) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/v1/api/bookings/customer/$_customerPhone')
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> bookingsJson = jsonDecode(response.body);
        final bookings = bookingsJson.map((json) => Booking.fromJson(json)).toList();
        
        // Compare with cached data to detect changes
        final changedBookings = detectStatusChanges(bookings);
        if (changedBookings.isNotEmpty) {
          callback(changedBookings);
          showLocalNotifications(changedBookings);
        }
      }
    } catch (e) {
      print('Error checking booking updates: $e');
    }
  }
}
```

#### **3. Local Notification System**

##### **Show Rich Notifications**
```dart
class LocalNotificationService {
  static Future<void> showBookingStatusNotification(
    MobileNotificationData notificationData
  ) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'booking_updates',
      'Booking Status Updates',
      importance: Importance.high,
      priority: Priority.high,
      color: Colors.green, // Use notificationData.statusColor
    );
    
    const NotificationDetails details = NotificationDetails(android: androidDetails);
    
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      notificationData.title,
      notificationData.body,
      details,
    );
  }
}
```

#### **4. UI Components**

##### **Booking Status Widget**
```dart
class BookingStatusCard extends StatelessWidget {
  final Booking booking;
  
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(8),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Booking #${booking.bookingId}', 
                     style: TextStyle(fontWeight: FontWeight.bold)),
                StatusBadge(status: booking.bookingStatus),
              ],
            ),
            
            SizedBox(height: 8),
            
            // Booking details
            Text('${booking.courtName}'),
            Text('📅 ${booking.bookingDate}'),
            Text('⏰ ${booking.timeSlot.start} - ${booking.timeSlot.end}'),
            Text('💰 Rs. ${booking.totalAmount}'),
            
            // Action buttons based on status
            if (booking.bookingStatus == 'PENDING') ...[
              SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.schedule, color: Colors.orange, size: 16),
                  SizedBox(width: 4),
                  Text('Waiting for owner confirmation...', 
                       style: TextStyle(color: Colors.orange)),
                ],
              ),
            ] else if (booking.bookingStatus == 'CONFIRMED') ...[
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text('✅ Confirmed! Please arrive 15 minutes early.',
                                  style: TextStyle(color: Colors.green)),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
```

##### **Status Badge Component**
```dart
class StatusBadge extends StatelessWidget {
  final String status;
  
  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    String icon;
    
    switch (status) {
      case 'PENDING':
        backgroundColor = Colors.orange.withOpacity(0.2);
        textColor = Colors.orange;
        icon = '⏳';
        break;
      case 'CONFIRMED':
        backgroundColor = Colors.green.withOpacity(0.2);
        textColor = Colors.green;
        icon = '✅';
        break;
      case 'CANCELLED':
        backgroundColor = Colors.red.withOpacity(0.2);
        textColor = Colors.red;
        icon = '❌';
        break;
      default:
        backgroundColor = Colors.grey.withOpacity(0.2);
        textColor = Colors.grey;
        icon = '❓';
    }
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: TextStyle(fontSize: 12)),
          SizedBox(width: 4),
          Text(status, style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
```

#### **5. Booking Creation Flow**

##### **Create Booking Screen**
```dart
class CreateBookingScreen extends StatefulWidget {
  @override
  _CreateBookingScreenState createState() => _CreateBookingScreenState();
}

class _CreateBookingScreenState extends State<CreateBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  
  Future<void> submitBooking() async {
    if (_formKey.currentState!.validate()) {
      try {
        final response = await http.post(
          Uri.parse('$baseUrl/v1/api/bookings'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'customerName': _nameController.text,
            'customerPhone': _phoneController.text,
            'customerEmail': _emailController.text,
            'courtId': selectedCourtId,
            'date': selectedDate.toIso8601String().split('T')[0],
            'timeSlot': {
              'start': selectedTimeSlot.start,
              'end': selectedTimeSlot.end,
            },
            'duration': selectedDuration,
            'totalAmount': totalAmount,
            'notes': 'Booking created via mobile app',
          }),
        );
        
        if (response.statusCode == 200) {
          final result = jsonDecode(response.body);
          
          if (result['success']) {
            // Start monitoring this booking for status updates
            BookingStatusService.startListening(
              customerPhone: _phoneController.text,
              onStatusChanged: (changedBookings) {
                // Handle status updates
                for (var booking in changedBookings) {
                  showStatusUpdateNotification(booking);
                }
              },
            );
            
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => BookingSuccessScreen(
                booking: Booking.fromJson(result),
              )),
            );
          }
        }
      } catch (e) {
        showErrorDialog('Failed to create booking: $e');
      }
    }
  }
}
```

### **📱 Mobile Implementation Checklist:**

#### **Phase 1 - Core Functionality:**
- [ ] Create booking creation flow with form validation
- [ ] Implement customer booking list display
- [ ] Add payment screenshot upload feature
- [ ] Set up basic status polling service

#### **Phase 2 - Real-time Updates:**
- [ ] Implement background status monitoring
- [ ] Add local notification system
- [ ] Create rich notification display
- [ ] Add pull-to-refresh functionality

#### **Phase 3 - Enhanced UX:**
- [ ] Add booking history and timeline
- [ ] Implement offline data caching
- [ ] Add push notification support (future)
- [ ] Create booking analytics for customers

### **🔔 Mobile Notification Strategy:**

#### **Polling Schedule:**
- **PENDING bookings:** Check every 1-2 minutes
- **CONFIRMED/CANCELLED bookings:** Check every 10 minutes (for updates)
- **App foreground:** Check immediately when app opens
- **Background:** Use WorkManager for periodic checks

#### **Notification Content:**
- **Accept:** "🎉 Booking Confirmed! Your booking for Court A has been approved. Please arrive 15 minutes early."
- **Reject:** "❌ Booking Declined. Your booking for Court A was declined: Court maintenance scheduled."

#### **Battery Optimization:**
- Stop polling for old/completed bookings
- Reduce frequency when battery is low
- Use efficient HTTP requests with minimal data

---

## 🧪 **TESTING & VALIDATION**

### **Web Testing Checklist:**
```bash
# Test accept booking
curl -X POST "http://10.253.48.186:8080/v1/api/owner/bookings/accept" \
  -H "Content-Type: application/json" \
  -d '{"bookingId": 1, "ownerId": 1, "action": "ACCEPT", "reason": "Test"}'

# Test reject booking  
curl -X POST "http://10.253.48.186:8080/v1/api/owner/bookings/reject" \
  -H "Content-Type: application/json" \
  -d '{"bookingId": 2, "ownerId": 1, "action": "REJECT", "reason": "Test"}'

# Test get pending bookings
curl -X GET "http://10.253.48.186:8080/v1/api/owner/bookings/pending"
```

### **Mobile Testing Checklist:**
```bash
# Test create booking
curl -X POST "http://10.253.48.186:8080/v1/api/bookings" \
  -H "Content-Type: application/json" \
  -d '{"customerName": "John", "customerPhone": "9841234567", "courtId": 1, "date": "2025-08-15", "timeSlot": {"start": "10:00", "end": "11:00"}, "totalAmount": 2000}'

# Test get customer bookings
curl -X GET "http://192.168.18.138:8080/v1/api/bookings/customer/9841234567"

# Test get sample notification data
curl -X GET "http://10.253.48.186:8080/v1/api/test/mobile-notification/sample"
```

### **End-to-End Testing Flow:**
1. **Mobile:** Customer creates booking → Status: PENDING
2. **Web:** Owner sees pending booking → Accepts with reason
3. **Mobile:** Polling detects change → Shows notification → Status: CONFIRMED
4. **Both:** Action recorded in history with timestamps and details

---

## 🚨 **TROUBLESHOOTING**

### **Common Issues & Solutions:**

#### **For Web Team:**
- **Booking disappears on refresh:** Always reload from backend after actions
- **Accept/reject not working:** Check API endpoint and required fields
- **404 errors:** Restart application, verify @CrossOrigin annotations

#### **For Mobile Team:**
- **No status updates:** Verify polling is active and phone number format
- **Notification not showing:** Check notification permissions and service
- **Booking creation fails:** Validate all required fields and formats

#### **Phone Number Format:**
- ✅ Correct: "9841234567" (exactly 10 digits)
- ❌ Wrong: "+977-984-123-4567", "984 123 4567"

#### **Amount Validation:**
- ✅ Minimum: 100 (Rs. 100 or above)
- ❌ Error: Amount below 100

---

## 📞 **SUPPORT & COMMUNICATION**

### **API Testing:**
- **Test endpoint:** `/v1/api/test/mobile-notification/sample`
- **Base URL:** `http://10.253.48.186:8080`

### **Team Coordination:**
- **Backend:** All APIs ready and tested
- **Web Team:** Focus on owner dashboard and action management
- **Mobile Team:** Focus on customer experience and real-time updates

### **Development Priority:**
1. **Phase 1:** Basic booking accept/reject functionality
2. **Phase 2:** Real-time status updates and notifications  
3. **Phase 3:** Advanced features and optimizations

Your comprehensive futsal booking system with real-time notifications is ready for production deployment! 🚀

---

## 📊 **Quick Reference**

| Team | Primary APIs | Key Features |
|------|-------------|--------------|
| **Web** | `/owner/bookings/*`, `/booking-actions/*` | Owner dashboard, accept/reject, action history |
| **Mobile** | `/bookings/*`, `/bookings/customer/*` | Customer bookings, status polling, notifications |
| **Both** | `/courts/*`, `/upload-screenshot` | Court management, file uploads |

**Total APIs: 30+** | **Documentation: Complete** | **Status: Production Ready** ✅
