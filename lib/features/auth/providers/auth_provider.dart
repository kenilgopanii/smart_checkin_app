import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

// User roles
enum UserRole { organizer, staff }

// User model for local storage
class UserModel {
  final String id;
  final String email;
  final String password;
  final UserRole role;

  UserModel({
    required this.id,
    required this.email,
    required this.password,
    required this.role,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'email': email,
    'password': password,
    'role': role.name,
  };

  factory UserModel.fromMap(Map map) => UserModel(
    id: map['id'],
    email: map['email'],
    password: map['password'],
    role: UserRole.values.byName(map['role']),
  );
}

class AuthState {
  final bool isAuthenticated;
  final UserModel? user;
  final String? error;
  final bool isLoading;

  const AuthState({
    this.isAuthenticated = false,
    this.user,
    this.error,
    this.isLoading = false,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    UserModel? user,
    String? error,
    bool? isLoading,
    bool clearError = false,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      error: clearError ? null : (error ?? this.error),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    _checkLoginStatus();
  }

  // Use a dedicated box for users
  Future<Box> _getUsersBox() async {
    if (!Hive.isBoxOpen('users_box')) {
      return await Hive.openBox('users_box');
    }
    return Hive.box('users_box');
  }

  // Session box for current login
  Future<Box> _getSessionBox() async {
    if (!Hive.isBoxOpen('session_box')) {
      return await Hive.openBox('session_box');
    }
    return Hive.box('session_box');
  }

  Future<void> _checkLoginStatus() async {
    final session = await _getSessionBox();
    final userId = session.get('current_user_id');
    
    if (userId != null) {
      final usersBox = await _getUsersBox();
      final userMap = usersBox.get(userId);
      if (userMap != null) {
        final user = UserModel.fromMap(userMap);
        state = state.copyWith(isAuthenticated: true, user: user);
        return;
      }
    }
    state = state.copyWith(isAuthenticated: false);
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    await Future.delayed(const Duration(milliseconds: 800)); // simulate network

    try {
      final usersBox = await _getUsersBox();
      
      // Find user
      UserModel? foundUser;
      for (var value in usersBox.values) {
        final user = UserModel.fromMap(value);
        if (user.email == email && user.password == password) {
          foundUser = user;
          break;
        }
      }

      if (foundUser != null) {
        final session = await _getSessionBox();
        await session.put('current_user_id', foundUser.id);
        
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: foundUser,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Invalid email or password.',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Login failed.');
      return false;
    }
  }

  Future<bool> register(String email, String password, UserRole role) async {
    state = state.copyWith(isLoading: true, clearError: true);
    await Future.delayed(const Duration(milliseconds: 800)); // simulate network

    try {
      final usersBox = await _getUsersBox();
      
      // Check if email exists
      for (var value in usersBox.values) {
        final user = UserModel.fromMap(value);
        if (user.email == email) {
          state = state.copyWith(
            isLoading: false,
            error: 'Email already exists.',
          );
          return false;
        }
      }

      // Create new user
      final newUser = UserModel(
        id: const Uuid().v4(),
        email: email,
        password: password,
        role: role,
      );

      await usersBox.put(newUser.id, newUser.toMap());

      // Auto login
      final session = await _getSessionBox();
      await session.put('current_user_id', newUser.id);

      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        user: newUser,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Registration failed.');
      return false;
    }
  }

  Future<void> logout() async {
    final session = await _getSessionBox();
    await session.delete('current_user_id');
    state = const AuthState(); // Reset state
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
