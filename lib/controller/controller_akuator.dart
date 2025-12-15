import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class AkuatorController extends GetxController {
  final box = GetStorage();

  // Grow Light
  RxBool grow1 = false.obs;
  RxBool grow2 = false.obs;
  RxBool grow3 = false.obs;
  RxBool grow4 = false.obs;

  // Mist (ON / OFF)
  RxBool mistMaker = false.obs;
  RxBool mistFan = false.obs;

  // Exhaust Fan
  RxBool exhaustFan = false.obs;

  // Jumlah grow aktif
  RxInt activeGrowCount = 0.obs;

  @override
  void onInit() {
    super.onInit();

    grow1.value = box.read('grow1') ?? false;
    grow2.value = box.read('grow2') ?? false;
    grow3.value = box.read('grow3') ?? false;
    grow4.value = box.read('grow4') ?? false;

    mistMaker.value = box.read('mistMaker') ?? false;
    mistFan.value = box.read('mistFan') ?? false;

    exhaustFan.value = box.read('exhaustFan') ?? false;

    ever(grow1, (_) => box.write('grow1', grow1.value));
    ever(grow2, (_) => box.write('grow2', grow2.value));
    ever(grow3, (_) => box.write('grow3', grow3.value));
    ever(grow4, (_) => box.write('grow4', grow4.value));

    ever(mistMaker, (_) => box.write('mistMaker', mistMaker.value));
    ever(mistFan, (_) => box.write('mistFan', mistFan.value));
    ever(exhaustFan, (_) => box.write('exhaustFan', exhaustFan.value));

    everAll([grow1, grow2, grow3, grow4], (_) => updateActiveGrowCount());
    updateActiveGrowCount();
  }

  void updateActiveGrowCount() {
    activeGrowCount.value =
        [grow1.value, grow2.value, grow3.value, grow4.value]
            .where((e) => e)
            .length;
  }
}
