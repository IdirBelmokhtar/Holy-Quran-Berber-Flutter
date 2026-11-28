import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// The two Quran readings offered by the app, each with its own Mushaf and
/// its own Kabyle translation data (numbering differs between them).
enum Riwaya { warsh, hafs }

extension RiwayaInfo on Riwaya {
  String get nameKey => this == Riwaya.warsh ? 'riwayaWarsh' : 'riwayaHafs';
  String get descriptionKey =>
      this == Riwaya.warsh ? 'riwayaWarshDesc' : 'riwayaHafsDesc';
}

class RiwayaController extends GetxController {
  static RiwayaController get instance =>
      GetInstance().putOrFind(() => RiwayaController());

  static const _key = 'RIWAYA';
  final _box = GetStorage();

  /// Warsh is the recommended default (the Kabyle translation was made for it).
  final Rx<Riwaya> current = Riwaya.warsh.obs;

  /// Whether the user already picked a riwaya (first-launch choice).
  bool get hasChosen => _box.read(_key) != null;

  bool get isWarsh => current.value == Riwaya.warsh;

  @override
  void onInit() {
    final saved = _box.read<String>(_key);
    current.value = saved == Riwaya.hafs.name ? Riwaya.hafs : Riwaya.warsh;
    super.onInit();
  }

  void choose(Riwaya riwaya) {
    current.value = riwaya;
    _box.write(_key, riwaya.name);
  }
}
