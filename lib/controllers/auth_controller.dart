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
  static const _allowedExtensions = ['.jpg', '.jpeg', '.png', '.webp'];

  /// Returns an error message if the picked image is not acceptable.
  String? validateProfileImage(String path, int sizeInBytes) {
    final lower = path.toLowerCase();
    if (!_allowedExtensions.any(lower.endsWith)) {
      return 'Please choose a JPG, PNG or WEBP image';
    }
    if (sizeInBytes > maxProfileImageBytes) {
      return 'Image is too large. Maximum size is 5 MB';
    }
    return null;
  }

  /// Creates the Auth user and Firestore profile.
  ///
  /// If [profileImagePath] is given, the image is uploaded to Cloudinary
  /// (unsigned preset) and the returned `secure_url` is saved as `photoUrl` in
  /// Firestore and on the Auth profile. A failed upload never leaves an
  /// orphaned Auth user: the Firestore document is still written with
  /// `photoUrl: null` and the reason is returned in
  /// [RegistrationResult.photoUploadError].
  Future<RegistrationResult> registerCustomer({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? profileImagePath,
    String? photoUrl,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    final uid = user.uid;

    String? resolvedPhotoUrl = photoUrl;
    String? photoUploadError;
    if (profileImagePath != null && profileImagePath.trim().isNotEmpty) {
      try {
        resolvedPhotoUrl = await _cloudinary.uploadImage(profileImagePath);
      } catch (e) {
        debugPrint('Cloudinary upload failed: $e');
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
    } catch (e) {
      debugPrint('Auth profile update failed: $e');
    }

    return RegistrationResult(
      user: newUser,
      photoUploadError: photoUploadError,
    );
  }
}
