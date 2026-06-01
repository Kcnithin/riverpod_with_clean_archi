# Developer Workflow: Building a New Feature

This document explains the practical, step-by-step workflow for adding a new feature (e.g., "Settings" or "Profile") to this Clean Architecture codebase. Following this exact order prevents circular dependencies and forces you to think about business logic before UI.

## Overview of the Flow
You should build layers from the **inside-out**. 
1. **Domain Layer:** What are the rules?
2. **Data Layer:** Where does the data come from?
3. **Presentation Layer:** How does it look and behave?

---

## Step 1: The Domain Layer (Business Rules)
*Wait to write any Riverpod or Freezed code here.*

**1. Create the Entity:**
Define the pure Dart object the application cares about.
```dart
// lib/features/profile/domain/entities/profile_entity.dart
import 'package:equatable/equatable.dart';

class ProfileEntity extends Equatable {
  final String username;
  final int age;

  const ProfileEntity({required this.username, required this.age});

  @override
  List<Object?> get props => [username, age];
}
```

**2. Create the Repository Interface:**
Define the contract for fetching data.
```dart
// lib/features/profile/domain/repositories/profile_repository.dart
import '../entities/profile_entity.dart';

abstract class ProfileRepository {
  Future<ProfileEntity> getProfile();
}
```

**3. Create the UseCase (Optional but Recommended):**
A single executable action that accesses the repository.
```dart
// lib/features/profile/domain/usecases/get_profile_usecase.dart
class GetProfileUseCase {
  final ProfileRepository repository;
  GetProfileUseCase(this.repository);

  Future<ProfileEntity> execute() => repository.getProfile();
}
```

---

## Step 2: The Data Layer (API & Data Gathering)
*Now you bring in Freezed, HTTP Clients, and Riverpod DI.*

**1. Create the Model (Freezed):**
Define the JSON schema and map it to your Entity.
```dart
// lib/features/profile/data/models/profile_model.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/profile_entity.dart';
part 'profile_model.freezed.dart';
part 'profile_model.g.dart';

@freezed
class ProfileModel with _$ProfileModel {
  const factory ProfileModel({
    required String username,
    required int user_age, // API specific key
  }) = _ProfileModel;

  factory ProfileModel.fromJson(Map<String, dynamic> json) => _$ProfileModelFromJson(json);
}

extension ProfileModelX on ProfileModel {
  ProfileEntity toEntity() => ProfileEntity(username: username, age: user_age);
}
```

**2. Create the Remote Data Source:**
Talk directly to your API Client (`Dio`). Create a `@riverpod` provider for it.
```dart
// lib/features/profile/data/data_sources/profile_remote_datasource.dart
abstract class ProfileRemoteDataSource {
  Future<ProfileModel> fetchProfile();
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final ApiClient apiClient;
  ProfileRemoteDataSourceImpl(this.apiClient);

  @override
  Future<ProfileModel> fetchProfile() async {
    final response = await apiClient.get('/profile');
    return ProfileModel.fromJson(response.data);
  }
}

@riverpod
ProfileRemoteDataSource profileRemoteDataSource(ProfileRemoteDataSourceRef ref) {
  return ProfileRemoteDataSourceImpl(ref.watch(apiClientProvider));
}
```

**3. Implement the Repository:**
Bind the Data Source to the Domain contract.
```dart
// lib/features/profile/data/repositories/profile_repository_impl.dart
class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;
  ProfileRepositoryImpl(this.remoteDataSource);

  @override
  Future<ProfileEntity> getProfile() async {
    final model = await remoteDataSource.fetchProfile();
    return model.toEntity(); // Map Model to Entity!
  }
}

@riverpod
ProfileRepository profileRepository(ProfileRepositoryRef ref) {
  return ProfileRepositoryImpl(ref.watch(profileRemoteDataSourceProvider));
}
```

---

## Step 3: The Presentation Layer (State Management)
*Connecting the Business Logic to the UI state.*

**1. Define the UI State (Freezed):**
What states can this screen be in?
```dart
// lib/features/profile/presentation/notifiers/profile_state.dart
@freezed
class ProfileState with _$ProfileState {
  const factory ProfileState.initial() = _Initial;
  const factory ProfileState.loading() = _Loading;
  const factory ProfileState.loaded(ProfileEntity profile) = _Loaded;
  const factory ProfileState.error(String message) = _Error;
}
```

**2. Create the Riverpod Notifier:**
Link UI events to your Repository/UseCases.
```dart
// lib/features/profile/presentation/notifiers/profile_notifier.dart
@riverpod
class ProfileNotifier extends _$ProfileNotifier {
  @override
  ProfileState build() => const ProfileState.initial();

  Future<void> fetch() async {
    state = const ProfileState.loading();
    try {
      final repository = ref.read(profileRepositoryProvider);
      final profile = await repository.getProfile();
      state = ProfileState.loaded(profile);
    } catch (e) {
      state = ProfileState.error(e.toString());
    }
  }
}
```

---

## Step 4: The Presentation Layer (User Interface)
*Build the actual Flutter Screen.*

Create your Screen using `ConsumerWidget` and `ref.watch()`.

```dart
// lib/features/profile/presentation/screens/profile_screen.dart
class ProfileScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: state.when(
        initial: () => Center(child: ElevatedButton(
            onPressed: () => ref.read(profileNotifierProvider.notifier).fetch(),
            child: const Text('Load Profile'),
        )),
        loading: () => const Center(child: CircularProgressIndicator()),
        loaded: (profile) => Center(child: Text('Hello, ${profile.username}')),
        error: (err) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
```

---

## Final Step: Generation & Routing
1. Whenever you have created new `@ riverpod` or `@ freezed` annotations, run:
```bash
dart run build_runner build -d
```
1. Open `lib/core/router/app_router.dart` and add your new `ProfileScreen` route.
2. Done! Your feature is fully integrated.
