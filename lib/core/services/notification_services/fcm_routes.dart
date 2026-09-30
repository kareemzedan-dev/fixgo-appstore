String? routeForFcmData(Map<String, dynamic> data) {
  final type = data['type']?.toString().trim() ?? '';
  if (type.isEmpty) return null;

  String value(String key) => data[key]?.toString().trim() ?? '';

  switch (type) {
    case 'chat':
      final otherUserId = value('otherUserId');
      return otherUserId.isEmpty ? '/chats' : '/chat-details/$otherUserId';
    case 'rating':
      final offerId = value('offerId');
      if (offerId.isEmpty) return '/notifications';
      final otherUserId = value('otherUserId');
      if (otherUserId.isEmpty) return '/ratings-and-reviews/$offerId';
      return '/service-details/$offerId/$otherUserId';
    case 'profile_view':
    case 'profile_update':
      return '/edit-profile';
    case 'favorite':
      return '/home/favorite';
    case 'nearby_job':
      return '/home/home';
    case 'verification':
      return '/account/verification';
    default:
      return '/notifications';
  }
}
