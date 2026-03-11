import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart' as drift;
import 'database/database.dart';
import 'database/connection.dart';

abstract class ApiClient {
  Future<String> fetchTaskOfTheDay();
}

class MockApiClient implements ApiClient {
  @override
  Future<String> fetchTaskOfTheDay() async {
    return "Игрушечная задача (Mock)";
  }
}

class RealApiClient implements ApiClient {
  @override
  Future<String> fetchTaskOfTheDay() async {
    await Future.delayed(const Duration(seconds: 1));
    return "Реальная задача с сервера (Real)";
  }
}

class TaskRepository {
  final AppDatabase db;
  final ApiClient apiClient;

  TaskRepository({required this.db, required this.apiClient});

  Stream<List<Task>> watchAllTasks() => db.watchAllTasksSorted();

  Future<void> addTask(String title) async {
    await db.insertTask(
      TasksCompanion(
        title: drift.Value(title),
        priority: const drift.Value(1),
        dueDate: drift.Value(DateTime.now().add(const Duration(days: 1))),
      ),
    );
  }

  Future<void> fetchAndSaveTaskFromApi() async {
    final title = await apiClient.fetchTaskOfTheDay();
    await addTask(title);
  }

  Future<void> toggleTask(Task task, bool isCompleted) async {
    await db.updateTask(task.copyWith(isCompleted: isCompleted));
  }

  Future<void> deleteTask(int id) async {
    await db.deleteTask(id);
  }
}

class WatchTasksUseCase {
  final TaskRepository repository;
  WatchTasksUseCase(this.repository);
  Stream<List<Task>> execute() => repository.watchAllTasks();
}

class AddTaskUseCase {
  final TaskRepository repository;
  AddTaskUseCase(this.repository);
  Future<void> execute(String title) => repository.addTask(title);
}

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);

  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase(openConnection()));

  if (kDebugMode) {
    getIt.registerLazySingleton<ApiClient>(() => MockApiClient());
  } else {
    getIt.registerLazySingleton<ApiClient>(() => RealApiClient());
  }

  getIt.registerLazySingleton<TaskRepository>(
    () => TaskRepository(
      db: getIt<AppDatabase>(),
      apiClient: getIt<ApiClient>(),
    ),
  );

  getIt.registerLazySingleton<WatchTasksUseCase>(() => WatchTasksUseCase(getIt<TaskRepository>()));
  getIt.registerLazySingleton<AddTaskUseCase>(() => AddTaskUseCase(getIt<TaskRepository>()));
}