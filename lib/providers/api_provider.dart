import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/api_service.dart';

/// Provider for the API service
final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});
