import 'dart:async';
import 'package:flutter/material.dart';
import 'package:study_tickets/providers/ShopProvider.dart';

class FocusProvider with ChangeNotifier {
  Timer? _timer;
  int totalSeconds = 0;
  int maxTime = 0;
  bool isRunning = false;
  int originalSeconds = 0;

  // Variables para avisar a la pantalla tras completar la sesión de estudio
  bool showingSuccess = false;
  int lastWonTickets = 0;

  void startTimer(ShopProvider shop, Function(int) onTick) {
    if (!isRunning && totalSeconds > 0) {
      isRunning = true;
      originalSeconds = totalSeconds;

      _timer = Timer.periodic(Duration(seconds: 1), (timer) {
        if (totalSeconds > 0) {
          totalSeconds--;
          onTick(totalSeconds);
          notifyListeners();
        } else {
          _finishFocus(shop);
        }
      });
      notifyListeners();
    }
  }

  void _finishFocus(ShopProvider shop) async {
    stopTimer();

    int focusedMinutes = originalSeconds ~/ 60;
    int requiredMinutes = shop.currentUser?.minutesToWinTickets ?? 10;
    lastWonTickets = focusedMinutes ~/ requiredMinutes;

    if (lastWonTickets > 0) {
      await shop.addTickets(lastWonTickets);
    }

    // Activamos la bandera para que la pantalla muestre el diálogo
    showingSuccess = true;
    notifyListeners();
  }

  // Metodo para que la pantalla nos diga que ya mostró el diálogo
  void resetSuccess() {
    showingSuccess = false;
  }

  void stopTimer() {
    _timer?.cancel();
    isRunning = false;
    notifyListeners();
  }

  void resetTimer() {
    stopTimer();
    totalSeconds = 0;
    maxTime = 0;
    originalSeconds = 0;
    showingSuccess = false;
    notifyListeners();
  }

  void setSeconds(int seconds) {
    totalSeconds = seconds;
    maxTime = seconds;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}