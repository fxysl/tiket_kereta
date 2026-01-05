import '../models/train_route.dart';
import '../models/waktu_route.dart';

class keretasercivice {
  // Simulasi mengambil data dari database server
  static List<TrainRoute> getRoutes() {
    return [
      TrainRoute(
        id: '1',
        namakereta: 'Argo Cheribon',
        tujuankereta: 'Cirebon - Jakarta',
        harga: 200000,
        berangkat: "08:00",
        kodekota: 'JKT',
        waktu: WaktuRoute(
          berangkat: '08:00',
          tiba: '12:30',
          durasi: '4 jam 30 menit',
        ),
      ),
      TrainRoute(
        id: '2',
        namakereta: 'KA Ciremai',
        tujuankereta: 'Cirebon - Bandung',
        harga: 150000,
        berangkat: "10:00",
        kodekota: 'BDG',
        waktu: WaktuRoute(
          berangkat: '10:00',
          tiba: '12:00',
          durasi: '2 jam',
        ),
      ),
      TrainRoute(
        id: '3',
        namakereta: 'Fajar Utama YK',
        tujuankereta: 'Cirebon - Yogyakarta',
        harga: 300000,
        berangkat: "15:45",
        kodekota: 'YOG',
        waktu: WaktuRoute(
          berangkat: '15:45',
          tiba: '23:15',
          durasi: '7 jam 30 menit',
        ),
      ),
      TrainRoute(
        id: '4',
        namakereta: 'Argo Bromo Anggrek',
        tujuankereta: 'Cirebon - Surabaya',
        harga: 550000,
        berangkat: "20:10",
        kodekota: 'SBY',
        waktu: WaktuRoute(
          berangkat: '20:10',
          tiba: '07:00',
          durasi: '10 jam 50 menit',
        ),
      ),
      TrainRoute(
        id: '5',
        namakereta: 'Lodaya',
        tujuankereta: 'Cirebon - Malang',
        harga: 250000,
        berangkat: "18:30",
        kodekota: 'MLG',
        waktu: WaktuRoute(
          berangkat: '18:30',
          tiba: '22:30',
          durasi: '4 jam',
        ),
      ),
      TrainRoute(
        id: '6',
        namakereta: 'Taksaka',
        tujuankereta: 'Cirebon - Solo',
        harga: 350000,
        berangkat: "12:15",
        kodekota: 'SOC',
        waktu: WaktuRoute(
          berangkat: '12:15',
          tiba: '16:45',
          durasi: '4 jam 30 menit',
        ),
      ),
      TrainRoute(
        id: '7',
        namakereta: 'Majapahit',
        tujuankereta  : 'Cirebon - Balikpapan',
        harga: 800000,
        berangkat: "14:20",
        kodekota: 'BLP',
        waktu: WaktuRoute(
          berangkat: '14:20',
          tiba: '21:30',
          durasi: '7 jam 10 menit',
        ),
      ),
    ];
  }
}

