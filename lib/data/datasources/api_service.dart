import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../models/models.dart';

class ApiService {
  final Dio _dio;

  ApiService({Dio? dio}) : _dio = dio ?? _createDio();

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptor for X-DB-NAME header
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers[ApiConstants.headerDbName] = ApiConstants.userGuid;
          return handler.next(options);
        },
        onError: (error, handler) {
          // Error will be handled by the caller
          return handler.next(error);
        },
      ),
    );

    return dio;
  }

  /// Fetch all meals
  Future<List<Meal>> getMeals() async {
    try {
      final response = await _dio.get(ApiConstants.meals);
      final data = response.data as List<dynamic>;
      return data
          .map((json) => Meal.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch meal by ID
  Future<Meal> getMealById(String id) async {
    try {
      final response = await _dio.get(ApiConstants.mealById(id));
      return Meal.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch all categories
  Future<List<Category>> getCategories() async {
    try {
      final response = await _dio.get(ApiConstants.categories);
      final data = response.data as List<dynamic>;
      return data
          .map((json) => Category.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch meals filtered by category
  Future<List<Meal>> getMealsByCategory(String category) async {
    try {
      final response = await _dio.get(
        ApiConstants.meals,
        queryParameters: {'category': category},
      );
      final data = response.data as List<dynamic>;
      return data
          .map((json) => Meal.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Create a new meal
  Future<Meal> createMeal(Map<String, dynamic> mealData) async {
    try {
      final response = await _dio.post(ApiConstants.meals, data: mealData);
      return Meal.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Update an existing meal
  Future<Meal> updateMeal(String id, Map<String, dynamic> mealData) async {
    try {
      final response = await _dio.put(
        ApiConstants.mealById(id),
        data: mealData,
      );
      return Meal.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Delete a meal
  Future<void> deleteMeal(String id) async {
    try {
      await _dio.delete(ApiConstants.mealById(id));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle Dio errors and convert to readable exception
  Exception _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception(
          'Connection timeout. Please check your internet connection.',
        );
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 404) {
          return Exception('Resource not found.');
        } else if (statusCode == 500) {
          return Exception('Server error. Please try again later.');
        }
        return Exception('Request failed with status: $statusCode');
      case DioExceptionType.cancel:
        return Exception('Request was cancelled.');
      case DioExceptionType.connectionError:
        return Exception('No internet connection.');
      default:
        return Exception('An unexpected error occurred.');
    }
  }
}
