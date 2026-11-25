import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../data/models/leaderboard_model.dart';
import '../../../data/services/gamification_service.dart';

class LeaderboardController extends GetxController {
  final GamificationService _service = Get.find<GamificationService>();

  final leaderboard = Rxn<LeaderboardModel>();
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadLeaderboard();
  }

  Future<void> loadLeaderboard() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      leaderboard.value = await _service.getWeeklyLeaderboard();
    } catch (error) {
      debugPrint('ERROR LEADERBOARD: $error');
      errorMessage.value = 'Gagal memuat papan peringkat.'.tr;
    } finally {
      isLoading.value = false;
    }
  }
}
