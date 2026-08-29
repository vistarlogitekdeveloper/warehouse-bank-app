import 'package:flutter/material.dart';

enum UserRole {
  superAdmin,
  operationsManager,
  warehouseAuditor,
  accounts,
}

class AppUser {
  final String name;
  final String email;
  final UserRole role;
  final String initials;

  const AppUser({
    required this.name,
    required this.email,
    required this.role,
    required this.initials,
  });

  String get roleDisplayName {
    switch (role) {
      case UserRole.superAdmin:
        return 'Super Admin';
      case UserRole.operationsManager:
        return 'Operations Manager';
      case UserRole.warehouseAuditor:
        return 'Warehouse Auditor';
      case UserRole.accounts:
        return 'Accounts & Billing';
    }
  }

  bool get canCreateWarehouse => role != UserRole.warehouseAuditor;
  bool get canDeleteWarehouse => role == UserRole.superAdmin;
  bool get canEditWarehouse => role == UserRole.superAdmin || role == UserRole.operationsManager;
}

class AuthProvider with ChangeNotifier {
  AppUser? _currentUser;
  bool _isLoading = false;

  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;

  AuthProvider() {
    // Default demo session for immediate quick start if desired
    _currentUser = const AppUser(
      name: 'Tanmay Sharma',
      email: 'tanmay@vistar.in',
      role: UserRole.operationsManager,
      initials: 'TS',
    );
  }

  Future<bool> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _isLoading = true;
    notifyListeners();

    // Simulate authenticating against Vistar Auth
    await Future.delayed(const Duration(milliseconds: 600));

    String name = 'Operations Staff';
    String initials = 'OS';

    if (email.contains('@')) {
      final handle = email.split('@').first;
      name = handle[0].toUpperCase() + handle.substring(1);
      initials = name.length >= 2 ? name.substring(0, 2).toUpperCase() : 'VS';
    }

    _currentUser = AppUser(
      name: name,
      email: email,
      role: role,
      initials: initials,
    );

    _isLoading = false;
    notifyListeners();
    return true;
  }

  void switchRole(UserRole newRole) {
    if (_currentUser != null) {
      _currentUser = AppUser(
        name: _currentUser!.name,
        email: _currentUser!.email,
        role: newRole,
        initials: _currentUser!.initials,
      );
      notifyListeners();
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
