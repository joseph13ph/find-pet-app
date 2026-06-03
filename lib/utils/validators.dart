class Validators {
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "El correo es obligatorio";
    }
    final RegExp regex = RegExp(r"^[^@]+@[^@]+\.[^@]+$");
    if (!regex.hasMatch(value.trim())) {
      return "Ingresa un correo valido";
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "La contraseña es obligatoria";
    }
    if (value.trim().length < 6) {
      return "Minimo 6 caracteres";
    }
    return null;
  }

  static String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return "$label es obligatorio";
    }
    return null;
  }
}
