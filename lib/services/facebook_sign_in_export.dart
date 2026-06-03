export 'facebook_sign_in_stub.dart'
    if (dart.library.html) 'facebook_sign_in_web.dart'
    if (dart.library.io) 'facebook_sign_in_mobile.dart';
