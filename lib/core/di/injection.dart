import 'package:get_it/get_it.dart';
import '../../data/datasources/local_database.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/character_repository_impl.dart';
import '../../data/repositories/progress_repository_impl.dart';
import '../../data/repositories/points_repository_impl.dart';
import '../../data/repositories/badge_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/character_repository.dart';
import '../../domain/repositories/progress_repository.dart';
import '../../domain/repositories/points_repository.dart';
import '../../domain/repositories/badge_repository.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Database
  final database = LocalDatabase();
  await database.init();
  getIt.registerSingleton<LocalDatabase>(database);

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt<LocalDatabase>()),
  );
  getIt.registerLazySingleton<CharacterRepository>(
    () => CharacterRepositoryImpl(getIt<LocalDatabase>()),
  );
  getIt.registerLazySingleton<ProgressRepository>(
    () => ProgressRepositoryImpl(getIt<LocalDatabase>()),
  );
  getIt.registerLazySingleton<PointsRepository>(
    () => PointsRepositoryImpl(getIt<LocalDatabase>()),
  );
  getIt.registerLazySingleton<BadgeRepository>(
    () => BadgeRepositoryImpl(getIt<LocalDatabase>()),
  );
}
