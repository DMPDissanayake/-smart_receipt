import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';
import 'package:smart_receipt/feature/auth/presentation/views/account_view.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/views/home_view.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/views/items_view.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/views/scan_receipt_view.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/views/voice_note_view.dart';

class Routes {
  static const String kHomeView = "kHomeView";
  static const String kScanReceiptView = "kScanReceiptView";
  static const String kVoiceNoteView = "kVoiceNoteView";
  static const String kItemsView = "kItemsView";
  static const String kAccountView = "kAccountView";

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.kHomeView:
        return PageTransition(
          settings: settings,
          child: const HomeView(),
          type: PageTransitionType.fade,
        );
      case Routes.kScanReceiptView:
        return PageTransition(
          settings: settings,
          child: const ScanReceiptView(),
          type: PageTransitionType.fade,
        );
      case Routes.kVoiceNoteView:
        return PageTransition(
          settings: settings,
          child: const VoiceNoteView(),
          type: PageTransitionType.fade,
        );
      case Routes.kItemsView:
        return PageTransition(
          settings: settings,
          child: const ItemsView(),
          type: PageTransitionType.fade,
        );
      case Routes.kAccountView:
        return PageTransition(
          settings: settings,
          child: const AccountView(),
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
