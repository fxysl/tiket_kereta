import 'waktu_route.dart';

class TrainRoute {
  final String id;
  final String namakereta;
  final String tujuankereta;
  final String berangkat;
  final int harga;
  final String kodekota;
  final WaktuRoute waktu;

  TrainRoute({
    required this.id,
    required this.namakereta,
    required this.tujuankereta,
    required this.berangkat,
    required this.harga,
    required this.kodekota,
    required this.waktu,
  });
}