/// Constantes globales de l'application.
/// Pour changer la devise, modifiez uniquement ce fichier.
class AppConstants {
  /// Symbole monétaire affiché partout dans l'app.
  static const String currency = 'DH';

  /// Format d'un prix : "210.00 DH"
  static String formatPrice(double amount) {
    return '${amount.toStringAsFixed(2)} $currency';
  }

  /// Format court pour les badges de réduction en montant : "-5.00 DH"
  static String formatDiscount(double amount) {
    return '-${amount.toStringAsFixed(2)} $currency';
  }
}
