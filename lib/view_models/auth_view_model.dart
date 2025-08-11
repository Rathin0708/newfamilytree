import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

class AuthViewModel with ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  bool _isLoading = false;
  bool _isEmailVerified = false;
  String? _error;
  UserModel? _currentUser;
  String? _verificationId;
  int? _resendToken;

  bool get isLoading => _isLoading;
  bool get isEmailVerified => _isEmailVerified;
  String? get error => _error;
  UserModel? get currentUser => _currentUser;

  // Check if user is already logged in and email is verified
  Future<bool> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = _authRepository.getCurrentUser();
      if (user != null) {
        _currentUser = await _authRepository.getUserData(user.uid);
        _isEmailVerified = user.emailVerified;
        
        if (!_isEmailVerified) {
          await _authRepository.sendEmailVerification();
        }
      }
      _isLoading = false;
      notifyListeners();
      return user != null && _isEmailVerified;
    } catch (e) {
      _error = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Login with email and password
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final userCredential = await _authRepository.signInWithEmailAndPassword(
        email.trim(),
        password,
      );
      
      if (userCredential.user != null) {
        _currentUser = await _authRepository.getUserData(userCredential.user!.uid);
        _isEmailVerified = userCredential.user!.emailVerified;
        
        if (!_isEmailVerified) {
          await _authRepository.signOut();
          await _authRepository.sendEmailVerification();
          throw FirebaseAuthException(
            code: 'email-not-verified',
            message: 'Please verify your email before logging in. A verification email has been sent.',
          );
        }
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Register new user
  Future<bool> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Create user with email and password
      final userCredential = await _authRepository.registerWithEmailAndPassword(
        email.trim(),
        password,
      );

      if (userCredential.user != null) {
        // Create user model
        final user = UserModel(
          id: userCredential.user!.uid,
          name: name.trim(),
          email: email.trim(),
          phoneNumber: phoneNumber.trim(),
          createdAt: DateTime.now(),
          isEmailVerified: false,
        );

        // Save user data to Firestore
        await _authRepository.saveUserData(user);
        _currentUser = user;
        _isEmailVerified = false;
        
        // Send verification email
        await _authRepository.sendEmailVerification();
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authRepository.sendPasswordResetEmail(email.trim());
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Resend verification email
  Future<bool> resendVerificationEmail() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authRepository.sendEmailVerification();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _authRepository.signOut();
      _currentUser = null;
      _isEmailVerified = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = _getErrorMessage(e);
      notifyListeners();
      rethrow;
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
  
  // Get user-friendly error message
  String _getErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'This email is already registered. Please use a different email or log in.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'operation-not-allowed':
          return 'Email/password accounts are not enabled.';
        case 'weak-password':
          return 'The password is too weak. Please choose a stronger password.';
        case 'user-disabled':
          return 'This account has been disabled. Please contact support.';
        case 'user-not-found':
          return 'No account found with this email. Please register first.';
        case 'wrong-password':
          return 'Incorrect password. Please try again.';
        case 'too-many-requests':
          return 'Too many login attempts. Please try again later.';
        case 'email-not-verified':
          return 'Please verify your email before logging in. A verification email has been sent.';
        default:
          return error.message ?? 'An error occurred. Please try again.';
      }
    }
    return error.toString();
  }
}
