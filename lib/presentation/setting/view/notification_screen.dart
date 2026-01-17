import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../api_service/api_controller.dart';
import '../../../core/utils/pref_utils.dart';
import '../../../core/utils/notification_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<Map<String, dynamic>> _allNotifications = [];
  List<Map<String, dynamic>> get _notifications => _allNotifications.where((item) => item['visible'] != false).toList();
  bool _isLoading = true;
  late ApiController _apiController;
  late PrefUtils _prefUtils;
  int _userId = 0;

  @override
  void initState() {
    super.initState();
    _apiController = Get.find<ApiController>();
    _prefUtils = PrefUtils();
    _loadUserDataAndNotifications();
  }

  Future<void> _loadUserDataAndNotifications() async {
    try {
      // Get user ID from preferences
      String? userIdStr = await _prefUtils.getString('user_id');
      if (userIdStr != null && userIdStr.isNotEmpty) {
        _userId = int.tryParse(userIdStr) ?? 0;
      }
      
      if (_userId > 0) {
        await _fetchNotifications();
      } else {
        print('ERROR: No user_id found in preferences');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading user data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchNotifications() async {
    try {
      setState(() {
        _isLoading = true;
      });
      
      final response = await _apiController.getNotifications(userId: _userId);
      
      if (response != null && response is Map) {
        if (response['status'] == true || response['status'] == 'true') {
          final notificationList = response['notifications'] as List<dynamic>;
          
          // Convert API response to our format
          List<Map<String, dynamic>> convertedNotifications = [];
          for (var item in notificationList) {
            convertedNotifications.add({
              'title': item['title']?.toString() ?? '',
              'message': item['message']?.toString() ?? '',
              'time': _formatTimeAgo(item['created_at']?.toString() ?? ''),
              'isRead': (item['is_read'] == 1 || item['is_read'] == '1') ? true : false,
              'icon': _getNotificationIcon(item['notify_type']?.toString() ?? ''),
              'id': item['id'], // Make sure to store the ID
              'visible': true, // Initially all notifications are visible
            });
          }
          
          setState(() {
            _allNotifications = convertedNotifications;
            _isLoading = false;
          });
        } else {
          print('API returned error: ${response['message']}');
          setState(() {
            _isLoading = false;
          });
        }
      } else {
        print('Invalid response format: $response');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error fetching notifications: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _formatTimeAgo(String createdAt) {
    if (createdAt.isEmpty) return '';
    
    try {
      DateTime notificationTime = DateTime.parse(createdAt);
      DateTime now = DateTime.now();
      Duration diff = now.difference(notificationTime);
      
      if (diff.inDays > 0) {
        return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
      } else if (diff.inHours > 0) {
        return '${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago';
      } else if (diff.inMinutes > 0) {
        return '${diff.inMinutes} min ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      print('Error parsing date: $e');
      return createdAt; // Return original string if parsing fails
    }
  }
  
  IconData _getNotificationIcon(String type) {
    // Map notification types to appropriate icons
    switch (type.toLowerCase()) {
      case 'message':
      case 'chat':
        return Icons.chat_bubble_outline;
      case 'account':
      case 'profile':
        return Icons.person_outline;
      case 'payment':
      case 'transaction':
        return Icons.account_balance_wallet_outlined;
      case 'system':
      case 'update':
        return Icons.system_update_alt;
      case 'free_counter':
        return Icons.add_circle_outline;
      default:
        return Icons.notifications_active;
    }
  }

  Future<void> _requestNotificationPermission() async {
    // Request notification permission
    await NotificationService.requestNotificationPermission();
    
    // Get and save FCM token
    String? fcmToken = await NotificationService.getAndSaveFcmToken();
    print('Notification permission requested and FCM token: $fcmToken');
    
    // If we have a valid user and FCM token, we might want to save the token to the server
    if (_userId > 0 && fcmToken != null && fcmToken.isNotEmpty) {
      // You can add API call to save FCM token to server here if needed
      print('FCM token will be saved to server for user ID: $_userId');
    }
  }

  void _markAsRead(int index) {
    print('Mark as read called with index: $index');
    
    // Get the original index in _allNotifications list
    int originalIndex = _allNotifications.indexOf(_notifications[index]);
    
    print('Original index for mark as read in _allNotifications: $originalIndex');
    
    if (originalIndex != -1) {
      // Optimistically update the UI
      setState(() {
        _allNotifications[originalIndex]['isRead'] = true;
      });
      
      // Get notification ID and call API in background
      int notificationId = int.tryParse(_allNotifications[originalIndex]['id'].toString()) ?? 0;
      
      print('Notification ID to mark as read: $notificationId');
      
      if (notificationId > 0) {
        // Call API to mark notification as read on server in background
        _apiController.markNotificationAsRead(
          userId: _userId,
          notificationId: notificationId,
        ).then((response) {
          if (response != null && response is Map && response['status'] != true) {
            // If API call failed, optionally revert the UI change
            print('Failed to mark notification as read on server: ${response?['message']}');
          } else {
            print('Successfully marked notification as read: $notificationId');
          }
        }).catchError((e) {
          print('Error marking notification as read: $e');
        });
      } else {
        print('Marked notification as read in UI (no ID available): ${_allNotifications[originalIndex]['title']}');
      }
    }
  }
  
  void _deleteNotification(int index) {
    print('Delete notification called with index: $index');
    print('_notifications length: ${_notifications.length}');
    print('_allNotifications length: ${_allNotifications.length}');
    
    // Get the original index in _allNotifications list
    int originalIndex = _allNotifications.indexOf(_notifications[index]);
    
    print('Original index in _allNotifications: $originalIndex');
    
    if (originalIndex != -1) {
      // Get the notification ID before hiding it
      int notificationId = int.tryParse(_allNotifications[originalIndex]['id'].toString()) ?? 0;
      
      print('Notification ID to delete: $notificationId');
      
      // Hide the notification from UI immediately by setting visible flag to false
      setState(() {
        _allNotifications[originalIndex]['visible'] = false;
      });
      
      if (notificationId > 0) {
        // Call API to delete notification on server in background
        _apiController.deleteNotification(
          userId: _userId,
          notificationId: notificationId,
        ).then((response) {
          if (response != null && response is Map && response['status'] != true) {
            print('Failed to delete notification on server: ${response?['message']}');
          } else {
            print('Successfully deleted notification: $notificationId');
          }
        }).catchError((e) {
          print('Error deleting notification: $e');
        });
      } else {
        print('Removed notification from UI (no ID available): $originalIndex');
      }
    } else {
      print('Could not find notification in _allNotifications');
    }
  }
  
  Future<void> _markAllAsRead() async {
    // Mark all notifications as read locally
    setState(() {
      for (var i = 0; i < _notifications.length; i++) {
        _notifications[i]['isRead'] = true;
      }
    });
        // This would typically be an API call to update notification read status
    print('Marked all notifications as read locally for user ID: $_userId');
  }

  Widget _createSwipeableNotification(BuildContext context, int index) {
    final item = _notifications[index];
    
    return Dismissible(
      key: Key('dismissible_$index'),
      direction: DismissDirection.endToStart, // Only allow right-to-left swipe for deletion
      onDismissed: (_) {
        _deleteNotification(index);
      },
      background: Container(
        color: Colors.transparent,
      ),
      secondaryBackground: Container(
        padding: const EdgeInsets.only(right: 20.0),
        alignment: Alignment.centerRight,
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: GestureDetector(
        onHorizontalDragEnd: (details) {
          // Check if the swipe was significant enough and in the right direction
          if (details.primaryVelocity != null && details.primaryVelocity! > 50) {
            // This is a rightward swipe, mark as read
            _markAsRead(index);
          }
        },
        child: Container(
          color: item['isRead'] ? Colors.transparent : Colors.blue.withOpacity(0.03),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: Stack(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: item['isRead'] ? Colors.grey.shade100 : const Color(0xFFE3F2FD),
                  child: Icon(item['icon'], color: item['isRead'] ? Colors.grey : Colors.blue, size: 22),
                ),
                if (!item['isRead'])
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      height: 12,
                      width: 12,
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Wrap the title in Expanded to prevent the overflow
                Expanded(
                  child: Text(
                    item['title'],
                    overflow: TextOverflow.ellipsis, // Adds "..." if text is too long
                    style: TextStyle(
                      fontWeight: item['isRead'] ? FontWeight.w500 : FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 8), // Give some breathing room
                Text(
                  item['time'],
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                item['message'],
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                  height: 1.3,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Light grey background
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _markAllAsRead();
            },
            child: const Text("Mark all read", style: TextStyle(color: Colors.blue)),
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
              ? _buildEmptyState()
              : ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: _notifications.length,
        separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFEEEEEE)),
        itemBuilder: (context, index) {
          final item = _notifications[index];
          // Create a unique key based on the notification ID to ensure stability
          final notificationKey = item['id'] != null ? 'notification_${item['id']}' : 'notification_index_$index';
          
          // Create a swipe-able container
          return Container(
            key: Key(notificationKey),
            child: _createSwipeableNotification(context, index),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined, size: 100, color: Colors.grey.shade300),
          const SizedBox(height: 20),
          const Text("No notifications yet", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
        ],
      ),
    );
  }
}