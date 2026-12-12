import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
  /// Firestore and on the Auth profile. A failed upload never blocks account
  /// creation; in that case `photoUrl` stays null and `false` is returned.
  /// Returns `true` when no photo was requested or it was uploaded.
  Future<bool> registerCustomer({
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

    var photoOk = true;
    var resolvedPhotoUrl = photoUrl;
    if (profileImagePath != null && profileImagePath.isNotEmpty) {
      try {
        resolvedPhotoUrl = await _cloudinary.uploadImage(
          profileImagePath,
          publicId: uid,
        );
      } catch (_) {
        photoOk = false;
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
    await user.updateDisplayName(newUser.fullName);
    if (resolvedPhotoUrl != null) {
      await user.updatePhotoURL(resolvedPhotoUrl);
    }

    await _firestore.collection('users').doc(uid).set(newUser.toMap());
    return photoOk;
  }
}
