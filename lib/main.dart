import 'package:flutter/widgets.dart';

import 'ui/ecran_accueil.dart';
import 'ui/theme.dart';

void main() => runApp(const Pixelium());

class Pixelium extends StatelessWidget {
  const Pixelium({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'Pixelium',
      color: Palette.sombre.fond,
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
      home: const EcranAccueil(),
    );
  }
}
