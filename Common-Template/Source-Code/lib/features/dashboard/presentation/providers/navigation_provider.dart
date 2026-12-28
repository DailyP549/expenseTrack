import 'package:material_ui/material_ui.dart';

/// Manages active bottom-navigation tab and modal flow coordination.
class NavigationProvider extends ChangeNotifier {
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  static const int dashboardTab = 0;
  static const int transactionsTab = 1;
  static const int analyticsTab = 2;
  static const int settingsTab = 3;

  void setTab(int index) {
    if (index < 0 || index > 3 || index == _currentIndex) {
      return;
    }
    _currentIndex = index;
    notifyListeners();
  }

  void goToDashboard() => setTab(dashboardTab);
  void goToTransactions() => setTab(transactionsTab);
  void goToAnalytics() => setTab(analyticsTab);
  void goToSettings() => setTab(settingsTab);
}
