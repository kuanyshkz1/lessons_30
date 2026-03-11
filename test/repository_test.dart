import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:lesson_30/locator.dart'; 

void main() {
  group('TaskRepository Tests', () {
    setUp(() {
      GetIt.instance.registerSingleton<ApiClient>(MockApiClient());
    });

    tearDown(() {
      GetIt.instance.reset();
    });

    test('ApiClient returns mock data', () async {
      final apiClient = GetIt.instance<ApiClient>();
      final result = await apiClient.fetchTaskOfTheDay();
      expect(result, "Игрушечная задача (Mock)");
    });
  });
}