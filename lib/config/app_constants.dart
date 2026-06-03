/// IDs opcionales (Facebook / Google client para Android).
class AppConstants {
  static const String googleWebClientId =
    '958756408568-ocsvj9n72i1i8kotdudkjjbga8em3vjj.apps.googleusercontent.com';

  static bool get hasGoogleWebClientConfigured =>
      googleWebClientId.isNotEmpty &&
      !googleWebClientId.startsWith('YOUR_WEB_CLIENT');

  static const String facebookAppId = '2066883963858662';

  static const String facebookClientToken = '1690c5f8d5cca968212ed487f4277a63';

  static bool get hasFacebookAppIdConfigured =>
      facebookAppId.isNotEmpty && !facebookAppId.startsWith('YOUR');

    // Supabase solo para imagenes (peticiones de storage)
    static const String supabaseUrl = 'https://tyixuirmvzpbqepiamcq.supabase.co';
    static const String supabaseAnonKey = 'sb_publishable_2SgQzT5CtgUtblUQHBC2_w_0Tf9CgoN';
    static const String supabaseImagesBucket = 'find_pet_images';

    static bool get hasSupabaseConfigured =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      !supabaseUrl.startsWith('YOUR_') &&
      !supabaseAnonKey.startsWith('YOUR_');
}
