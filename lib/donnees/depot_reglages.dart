import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Choix d'apparence, dans l'ordre affiché par les paramètres.
enum Apparence { telephone, sombre, clair }

/// Réglages gardés sur le téléphone ; prévient l'écran à chaque changement.
class DepotReglages extends ChangeNotifier {
  DepotReglages._(this._stockage, this._apparence);

  static const _cleApparence = 'apparence';

  final SharedPreferencesAsync _stockage;
  Apparence _apparence;

  Apparence get apparence => _apparence;

  /// Sans choix enregistré (premier lancement) : le mode du téléphone.
  static Future<DepotReglages> charger() async {
    final stockage = SharedPreferencesAsync();
    final nom = await stockage.getString(_cleApparence);
    return DepotReglages._(
      stockage,
      Apparence.values.asNameMap()[nom] ?? Apparence.telephone,
    );
  }

  Future<void> choisirApparence(Apparence choix) async {
    if (choix == _apparence) return;
    _apparence = choix;
    notifyListeners();
    await _stockage.setString(_cleApparence, choix.name);
  }
}
