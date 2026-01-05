import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../utils/logger.dart';

class AuthResponse<T> {
  final T? data;
  final String? err;

  AuthResponse({this.data, this.err});

  bool get hasError => err != null;
  bool get isSuccess => !hasError && data != null;
}

class AuthProvider extends ChangeNotifier {
  User? _user;
  Session? _session;
  bool _isLoading = true;
  bool _isAuthenticated = false;

  User? get user => _user;
  Session? get session => _session;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;

  AuthProvider() {
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    Logger.info('Initializing authentication', tag: 'AuthProvider');
    await SupabaseService.updateElectionStatuses();
    _isLoading = true;
    notifyListeners();

    try {
      // Check for existing session
      _session = SupabaseService.client.auth.currentSession;
      _user = SupabaseService.client.auth.currentUser;

      if (_user != null) {
        // Check if the user exists in the database
        final userExists = await SupabaseService.doesUserExist(_user!.id);
        if (userExists) {
          _isAuthenticated = true;
          Logger.success(
            'Existing session found for user: ${_user?.email}',
            tag: 'AuthProvider',
          );
        } else {
          // User has been removed from the database, so sign them out
          Logger.warning(
            'User ${_user?.email} not found in database. Signing out.',
            tag: 'AuthProvider',
          );
          await signOut();
          _isAuthenticated = false;
        }
      } else {
        _isAuthenticated = false;
        Logger.info('No existing session found', tag: 'AuthProvider');
      }

      // Listen to auth state changes
      SupabaseService.client.auth.onAuthStateChange.listen((data) {
        final AuthChangeEvent event = data.event;
        final Session? session = data.session;

        if (event == AuthChangeEvent.signedIn && session != null) {
          Logger.success(
            'User signed in: ${session.user.email}',
            tag: 'AuthProvider',
          );
          _session = session;
          _user = session.user;
          _isAuthenticated = true;
          notifyListeners();
        } else if (event == AuthChangeEvent.signedOut) {
          Logger.info('User signed out', tag: 'AuthProvider');
          _session = null;
          _user = null;
          _isAuthenticated = false;
          notifyListeners();
        }
      });
    } catch (e, stackTrace) {
      Logger.error(
        'Error initializing auth',
        tag: 'AuthProvider',
        error: e,
        stackTrace: stackTrace,
      );
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign in with email and password
  Future<AuthResponse<Session>> signIn(String identifier, String password, {bool isLoginWithEmail = true}) async {
    Logger.info('Attempting sign in for: $identifier', tag: 'AuthProvider');
    try {
      String? email = identifier;
      if (!isLoginWithEmail) {
        email = await SupabaseService.getEmailForStudentId(identifier);
        if (email == null) {
          return AuthResponse<Session>(err: 'User not found with this Student ID');
        }
      }

      final response = await SupabaseService.client.auth.signInWithPassword(
        email: email!,
        password: password,
      );

      if (response.session != null) {
        Logger.success('Sign in successful for: $identifier', tag: 'AuthProvider');
        _session = response.session;
        _user = response.session!.user;
        _isAuthenticated = true;
        notifyListeners();
        return AuthResponse<Session>(data: response.session);
      } else {
        final errorMsg = response.user == null
            ? 'Invalid credentials'
            : 'Sign in failed';
        Logger.warning(
          'Sign in failed for: $identifier - $errorMsg',
          tag: 'AuthProvider',
        );
        return AuthResponse<Session>(err: errorMsg);
      }
    } catch (e, stackTrace) {
      Logger.error(
        'Sign in error for: $identifier',
        tag: 'AuthProvider',
        error: e,
        stackTrace: stackTrace,
      );
      return AuthResponse<Session>(err: e.toString());
    }
  }

  // Sign up with email and password
  Future<AuthResponse<Session>> signUp(
    String email,
    String password, {
    Map<String, dynamic>? metadata,
  }) async {
    Logger.info('Attempting sign up for: $email', tag: 'AuthProvider');
    try {
      final response = await SupabaseService.client.auth.signUp(
        email: email,
        password: password,
        data: metadata,
      );

      // If session exists, user is immediately authenticated (email confirmation disabled)
      if (response.session != null) {
        Logger.success(
          'Sign up successful with immediate session for: $email',
          tag: 'AuthProvider',
        );
        _session = response.session;
        _user = response.session!.user;
        _isAuthenticated = true;
        notifyListeners();
        return AuthResponse<Session>(data: response.session);
      }
      // If user was created but no session (email confirmation may be required),
      // try to sign them in automatically to allow immediate access
      else if (response.user != null) {
        Logger.info(
          'User created but no session, attempting automatic sign in for: $email',
          tag: 'AuthProvider',
        );
        // Wait a brief moment for the user to be fully created in the system
        await Future.delayed(const Duration(milliseconds: 500));

        // Attempt to sign in immediately after signup
        // This will work if email confirmation is disabled in Supabase settings
        try {
          final signInResponse = await SupabaseService.client.auth
              .signInWithPassword(email: email, password: password);

          if (signInResponse.session != null) {
            Logger.success(
              'Automatic sign in successful after signup for: $email',
              tag: 'AuthProvider',
            );
            _session = signInResponse.session;
            _user = signInResponse.session!.user;
            _isAuthenticated = true;
            notifyListeners();
            return AuthResponse<Session>(data: signInResponse.session);
          }
        } catch (signInError) {
          Logger.warning(
            'First automatic sign in attempt failed for: $email, retrying...',
            tag: 'AuthProvider',
            error: signInError,
          );
          // Sign in failed - this typically means email confirmation is required
          // Try one more time after a longer delay (sometimes there's a brief delay)
          await Future.delayed(const Duration(milliseconds: 1000));
          try {
            final retrySignIn = await SupabaseService.client.auth
                .signInWithPassword(email: email, password: password);

            if (retrySignIn.session != null) {
              Logger.success(
                'Retry automatic sign in successful for: $email',
                tag: 'AuthProvider',
              );
              _session = retrySignIn.session;
              _user = retrySignIn.session!.user;
              _isAuthenticated = true;
              notifyListeners();
              return AuthResponse<Session>(data: retrySignIn.session);
            }
          } catch (retryError) {
            // Still failed - email confirmation is likely required
            Logger.warning(
              'Automatic sign in failed after retry for: $email. User created but email verification may be required.',
              tag: 'AuthProvider',
              error: retryError,
            );
            // For now, we'll allow them to proceed but they'll need to verify email
            // IMPORTANT: To allow immediate access without email verification,
            // disable "Enable email confirmations" in Supabase Dashboard:
            // Authentication > Settings > "Enable email confirmations" (turn OFF)
            _user = response.user;
            _isAuthenticated = true;
            notifyListeners();
            // Return success with null session - the user exists but needs email verification
            return AuthResponse<Session>(data: null);
          }

          // Fallback
          Logger.warning(
            'Sign up completed but no session obtained for: $email',
            tag: 'AuthProvider',
          );
          _user = response.user;
          _isAuthenticated = true;
          notifyListeners();
          return AuthResponse<Session>(data: null);
        }

        // If we get here, user was created but sign in didn't work
        // Still allow them to proceed
        Logger.warning(
          'User created but sign in did not work for: $email',
          tag: 'AuthProvider',
        );
        _user = response.user;
        _isAuthenticated = true;
        notifyListeners();
        return AuthResponse<Session>(data: null);
      } else {
        Logger.error(
          'Sign up failed - no user created for: $email',
          tag: 'AuthProvider',
        );
        return AuthResponse<Session>(err: 'Sign up failed. Please try again.');
      }
    } catch (e, stackTrace) {
      Logger.error(
        'Sign up error for: $email',
        tag: 'AuthProvider',
        error: e,
        stackTrace: stackTrace,
      );
      return AuthResponse<Session>(err: e.toString());
    }
  }

  // Sign out
  Future<AuthResponse<void>> signOut() async {
    Logger.info('Signing out user: ${_user?.email}', tag: 'AuthProvider');
    try {
      await SupabaseService.client.auth.signOut();
      Logger.success('Sign out successful', tag: 'AuthProvider');
      _session = null;
      _user = null;
      _isAuthenticated = false;
      notifyListeners();
      return AuthResponse<void>(data: null);
    } catch (e, stackTrace) {
      Logger.error(
        'Sign out error',
        tag: 'AuthProvider',
        error: e,
        stackTrace: stackTrace,
      );
      return AuthResponse<void>(err: e.toString());
    }
  }

  // Get current user
  Future<AuthResponse<User>> getCurrentUser() async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user != null) {
        return AuthResponse<User>(data: user);
      } else {
        return AuthResponse<User>(err: 'No user found');
      }
    } catch (e) {
      return AuthResponse<User>(err: e.toString());
    }
  }

  // Get current session
  Future<AuthResponse<Session>> getSession() async {
    try {
      final session = SupabaseService.client.auth.currentSession;
      if (session != null) {
        return AuthResponse<Session>(data: session);
      } else {
        return AuthResponse<Session>(err: 'No session found');
      }
    } catch (e) {
      return AuthResponse<Session>(err: e.toString());
    }
  }

  // Reset password
  Future<AuthResponse<void>> resetPassword(String email) async {
    Logger.info('Resetting password for: $email', tag: 'AuthProvider');
    try {
      await SupabaseService.client.auth.resetPasswordForEmail(email);
      Logger.success(
        'Password reset email sent to: $email',
        tag: 'AuthProvider',
      );
      return AuthResponse<void>(data: null);
    } catch (e, stackTrace) {
      Logger.error(
        'Password reset error for: $email',
        tag: 'AuthProvider',
        error: e,
        stackTrace: stackTrace,
      );
      return AuthResponse<void>(err: e.toString());
    }
  }

  // Update password
  Future<AuthResponse<void>> updatePassword(String password) async {
    Logger.info(
      'Updating password for user: ${_user?.email}',
      tag: 'AuthProvider',
    );
    try {
      await SupabaseService.client.auth.updateUser(
        UserAttributes(password: password),
      );
      Logger.success('Password updated successfully', tag: 'AuthProvider');
      return AuthResponse<void>(data: null);
    } catch (e, stackTrace) {
      Logger.error(
        'Password update error',
        tag: 'AuthProvider',
        error: e,
        stackTrace: stackTrace,
      );
      return AuthResponse<void>(err: e.toString());
    }
  }
}
