import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/views/home_view.dart';

class Routes {
  static const String kHomeView = "kHomeView";

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.kHomeView:
        return PageTransition(
          settings: settings,
          child: const HomeView(),
          type: PageTransitionType.fade,
        );

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text("Invalid Route"))),
        );
    }
  }
}
