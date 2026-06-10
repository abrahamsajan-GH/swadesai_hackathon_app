import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_endpoints.dart';

class CurrentUserIdNotifier extends Notifier<String> {
  @override
  String build() => 'user_1';
  
  void setUserId(String id) => state = id;
}

final currentUserIdProvider = NotifierProvider<CurrentUserIdNotifier, String>(CurrentUserIdNotifier.new);

final dioClientProvider = Provider<DioClient>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  return DioClient(userId);
});

class DioClient {
  late final Dio _dio;
  
  DioClient(String userId) {
    _dio = Dio(BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'X-User-Id': userId,
      },
    ));

    _dio.interceptors.add(LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      error: true,
    ));
  }

  Dio get dio => _dio;
}
