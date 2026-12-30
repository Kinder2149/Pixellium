import 'package:flutter/widgets.dart';

import 'donnees/depot_reglages.dart';
import 'jeux/demineur/ecran_niveaux.dart';
import 'jeux/solitaire/depart_solitaire.dart';
import 'ui/ecran_accueil.dart';
import 'ui/ecran_parametres.dart';
import 'ui/ecran_statistiques.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lu avant le premier écran : pas d'éclair dans le mauvais mode.
  runApp(Pixelium(reglages: await DepotReglages.charger()));
}

class Pixelium extends StatelessWidget {
  const Pixelium({super.key, required this.reglages});

  final DepotReglages reglages;

  @override
  Widget build(BuildContext context) {
    return Reglages(
      depot: reglages,
      child: WidgetsApp(
        title: 'Pixelium',
        color: Palette.sombre.fond,
        debugShowCheckedModeBanner: false,
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (context, _, _) => builder(context),
            ),
        home: const EcranAccueil(),
        routes: {
          EcranParametres.route: (_) => const EcranParametres(),
          EcranMentions.route: (_) => const EcranMentions(),
          EcranStatistiques.route: (_) => const EcranStatistiques(),
          EcranNiveaux.route: (_) => const EcranNiveaux(),
          DepartSolitaire.route: (_) => const DepartSolitaire(),
        },
      ),
    );
  }
}
