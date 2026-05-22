class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://meal-db-sandy.vercel.app';
  static const String userGuid = '8e0c33b3-aa52-4fda-8858-34c0d181813e';
  static const String headerDbName = 'X-DB-NAME';

  // Endpoints
  static const String meals = '/meals';
  static const String categories = '/categories';

  static String mealById(String id) => '/meals/$id';
}
