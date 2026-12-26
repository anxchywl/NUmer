import 'package:google_sign_in/google_sign_in.dart';
import 'package:numer_app/features/auth/auth.dart';

class FakeGoogle implements GoogleChooser {
  GoogleAccount? account = (email: 'aru@nu.edu.kz', idToken: 'token');
  GoogleSignInException? failure;
  int asked = 0;

  @override
  Future<GoogleAccount?> choose() async {
    asked++;
    if (failure case final failure?) throw failure;
    return account;
  }
}
