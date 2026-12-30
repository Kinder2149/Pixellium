import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Choix d'apparence, dans l'ordre affiché par les paramètres.
enum Apparence { telephone, sombre, clair }

/// Réglages gardés sur le téléphone ; prévient l'écran à chaque changement.
class DepotReglages extends ChangeNotifier {
  DepotReglages._(this._stockage, this._apparence, this._cartesTirees);

  static const _cleApparence = 'apparence';
  static const _cleCartesTirees = 'solitaire_cartes_tirees';

  final SharedPreferencesAsync _stockage;
  Apparence _apparence;

  Apparence get apparence => _apparence;

  /// Solitaire : 1 ou 3 cartes par tirage ; 3 sans choix enregistré.
  int _cartesTirees;
  int get cartesTirees => _cartesTirees;

  /// Sans choix enregistré (premier lancement) : le mode du téléphone.
  static Future<DepotReglages> charger() async {
    final stockage = SharedPreferencesAsync();
    final nom = await stockage.getString(_cleApparence);
    return DepotReglages._(
      stockage,
      Apparence.values.asNameMap()[nom] ?? Apparence.telephone,
      await stockage.getInt(_cleCartesTirees) == 1 ? 1 : 3,
    );
  }

  Future<void> choisirApparence(Apparence choix) async {
    if (choix == _apparence) return;
    _apparence = choix;
    notifyListeners();
    await _stockage.setString(_cleApparence, choix.name);
  }

  Future<void> choisirCartesTirees(int nombre) async {
    if (nombre == _cartesTirees) return;
    _cartesTirees = nombre;
    notifyListeners();
    await _stockage.setInt(_cleCartesTirees, nombre);
  }
}
