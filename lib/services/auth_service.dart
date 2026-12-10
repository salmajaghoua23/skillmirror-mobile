import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:skill_mirror/services/push_notification_service.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;

  Future<User?> signInWithGoogle() async {
    final googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return null; // l'utilisateur a annulé
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final result = await _auth.signInWithCredential(credential);
    // Enregistrer le token Firebase Cloud Messaging
    if (result.user != null) {
      await PushNotificationService.registerToken();
    }

    return result.user;
  }

  Future<void> signOut() async {
    // Désenregistrer le token avant la déconnexion
    await PushNotificationService.unregisterToken();
    await GoogleSignIn().signOut();
    await _auth.signOut();
  }
}
