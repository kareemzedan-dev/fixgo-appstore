import 'package:fixgo/core/services/notification_services/fcm_routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('routeForFcmData', () {
    test('opens the chat of the sender', () {
      expect(
        routeForFcmData({'type': 'chat', 'otherUserId': 'user-2'}),
        '/chat-details/user-2',
      );
    });

    test('opens the chats list when the sender is missing', () {
      expect(routeForFcmData({'type': 'chat'}), '/chats');
    });

    test('opens the reviewed service', () {
      expect(
        routeForFcmData({
          'type': 'rating',
          'offerId': 'offer-1',
          'otherUserId': 'user-2',
        }),
        '/service-details/offer-1/user-2',
      );
    });

    test('opens reviews when the reviewer id is missing', () {
      expect(
        routeForFcmData({'type': 'rating', 'offerId': 'offer-1'}),
        '/ratings-and-reviews/offer-1',
      );
    });

    test('opens the screen that matches each notification type', () {
      expect(routeForFcmData({'type': 'favorite'}), '/home/favorite');
      expect(routeForFcmData({'type': 'nearby_job'}), '/home/home');
      expect(routeForFcmData({'type': 'verification'}), '/account/verification');
      expect(routeForFcmData({'type': 'profile_update'}), '/edit-profile');
      expect(routeForFcmData({'type': 'unknown'}), '/notifications');
    });

    test('ignores an empty payload', () {
      expect(routeForFcmData({}), isNull);
    });
  });
}
