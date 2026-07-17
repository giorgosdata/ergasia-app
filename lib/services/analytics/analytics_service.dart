class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  Future<void> setUser() async {}
  Future<void> mapOpened() async {}
  Future<void> profileCompleted() async {}
  Future<void> chatOpened({required String chatId}) async {}
  Future<void> messageSent({required String chatId}) async {}
  Future<void> userBlocked() async {}
  Future<void> userReported({String? reason}) async {}
}
