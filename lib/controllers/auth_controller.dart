import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/registration_result.dart';
import '../models/user_model.dart';
import '../services/cloudinary_service.dart';

class AuthController {
  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;
  final CloudinaryService _cloudinary;

  AuthController({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    CloudinaryService? cloudinary,
  }) : _authOverride = auth,
       _firestoreOverride = firestore,
       _cloudinary = cloudinary ?? CloudinaryService();

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  String? validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static const int maxProfileImageBytes = 5 * 1024 * 1024;
  static const _allowedExtensions = [
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.heic',
    '.heif',
  ];

  /// Returns an error message if the picked image is not acceptable.
  ///
  /// Allows extensionless cached filenames from Android Photo Picker while
  /// rejecting unsupported extensions and files over 5 MB.
  String? validateProfileImage(String path, int sizeInBytes) {
    final filename = path.trim().split(RegExp(r'[\\/]')).last.toLowerCase();
    final hasExtension = filename.contains('.');
    if (hasExtension && !_allowedExtensions.any(filename.endsWith)) {
      return 'Please choose a JPG, PNG or WEBP image';
    }
    if (sizeInBytes > maxProfileImageBytes) {
      return 'Image is too large. Maximum size is 5 MB';
    }
    return null;
  }

  /// Creates the Auth user, uploads the profile photo (if provided), and writes
  /// the Firestore profile document.
  ///
  /// Strictly awaits the Cloudinary upload before writing `users/{uid}` so
  /// `photoUrl` contains the HTTPS `secure_url`. A failed upload never leaves
  /// an orphaned Auth user: the Firestore document is still written with
  /// `photoUrl: null` and the reason is returned in
  /// [RegistrationResult.photoUploadError].
  Future<RegistrationResult> registerCustomer({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? profileImagePath,
    Uint8List? profileImageBytes,
    String? profileImageFilename,
    String? photoUrl,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    final uid = user.uid;

    String? resolvedPhotoUrl = _sanitizeHttpsUrl(photoUrl);
    String? photoUploadError;
    final hasBytes = profileImageBytes != null && profileImageBytes.isNotEmpty;
    final hasPath =
        profileImagePath != null && profileImagePath.trim().isNotEmpty;

    if (hasBytes || hasPath) {
      try {
        final uploadedUrl = hasBytes
            ? await _cloudinary.uploadImageBytes(
                profileImageBytes,
                filename:
                    profileImageFilename ??
                    profileImagePath ??
                    'profile_photo.jpg',
              )
            : await _cloudinary.uploadImage(profileImagePath!);
        resolvedPhotoUrl = _sanitizeHttpsUrl(uploadedUrl);
        if (resolvedPhotoUrl == null) {
          throw const CloudinaryUploadException(
            'Cloudinary returned an invalid HTTPS URL.',
          );
        }
      } catch (e, stackTrace) {
        debugPrint('Cloudinary upload failed: $e\n$stackTrace');
        photoUploadError = e is CloudinaryUploadException
            ? e.message
            : e.toString();
      }
    }

    final newUser = UserModel(
      uid: uid,
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: email.trim(),
      role: 'customer',
      photoUrl: resolvedPhotoUrl,
    );

    // Write Firestore first so the profile exists even if the Auth profile
    // updates below fail.
    await _firestore.collection('users').doc(uid).set(newUser.toMap());
    try {
      await user.updateDisplayName(newUser.fullName);
      if (resolvedPhotoUrl != null) {
        await user.updatePhotoURL(resolvedPhotoUrl);
      }
    } catch (e, stackTrace) {
      debugPrint('Auth profile update failed: $e\n$stackTrace');
    }

    return RegistrationResult(
      user: newUser,
      photoUploadError: photoUploadError,
    );
  }

  /// Checks whether a Firebase user is currently signed in and loads their
  /// Firestore profile from `users/{uid}`.
  ///
  /// Returns `null` when unauthenticated, offline, or when Firebase is not
  /// initialized (e.g., during widget tests) so startup never stalls.
  Future<UserModel?> checkCurrentSession() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (!doc.exists) return null;
      final data = doc.data();
      if (data == null) return null;
      return UserModel.fromMap(data);
    } catch (e, stackTrace) {
      debugPrint('Session check skipped/failed: $e\n$stackTrace');
      return null;
    }
  }

  String? _sanitizeHttpsUrl(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty || !trimmed.startsWith('https://')) return null;
    return trimmed;
  }
}
