import 'dart:math';

class TicketGenerator {
  // Fungsi untuk membuat kode unik
  static String generateCode(String cityCode, String passengerName) {
    // 1. Ambil 2 huruf pertama nama (Di-uppercase)
    // Jika nama cuma 1 huruf, tambahkan 'X'
    String initials = passengerName.length >= 2 
        ? passengerName.substring(0, 2).toUpperCase() 
        : "${passengerName.toUpperCase()}X";

    // 2. Generate 4 angka acak (1000 - 9999)
    int randomNumber = Random().nextInt(9000) + 1000;

    // 3. Gabungkan: KODEKOTA-INISIAL-ANGKA
    return "$cityCode-$initials-$randomNumber";
  }
}