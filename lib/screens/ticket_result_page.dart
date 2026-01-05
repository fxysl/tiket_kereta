import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/train_route.dart'; 
import '../utils/currency_helper.dart';

class TicketResultPage extends StatelessWidget {
  final String bookingCode;
  final String name;
  final TrainRoute route;
  final int tiket;
  final int totalPrice;
  final String paymentMethod;
  final int payAmount;
  final int change;

  const TicketResultPage({
    super.key,
    required this.bookingCode,
    required this.name,
    required this.route,
    required this.tiket,
    required this.totalPrice,
    required this.paymentMethod,
    required this.payAmount,
    required this.change,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("E-Ticket KAI CIREBON"),
        backgroundColor: const Color.fromARGB(255, 241, 22, 22),
        automaticallyImplyLeading: false, // Hilangkan tombol back biar user gak bisa balik
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("PEMBAYARAN BERHASIL!", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 10),
            
            // WIDGET TIKET (Bentuk Card)
            ClipPath(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2)],
                ),
                child: Column(
                  children: [
                    // Header Tiket (Warna Oranye Khas KAI)
                    Container(
                      height: 80,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                      ),
                      padding: const EdgeInsets.all(15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Icon(Icons.train, color: Colors.white, size: 40),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text("KAI ACCESS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                              Text(bookingCode, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                            ],
                          )
                        ],
                      ),
                    ),

                    // Body Tiket
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _ticketItem("Nama Penumpang", name),
                          const Divider(height: 20),
                          _ticketItem("Kereta Api", route.namakereta),
                          _ticketItem("Rute Perjalanan", route.tujuankereta),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: _ticketItem("Jam Berangkat", route.berangkat, alignLeft: true)),
                              Expanded(child: _ticketItem("Jumlah Tiket", "$tiket Pax", alignRight: true)),
                            ],
                          ),
                          const Divider(height: 20, thickness: 2),
                          _ticketItem("Metode Bayar", paymentMethod),
                          _ticketItem("Total Lunas", CurrencyHelper.formatRupiah(totalPrice), isBold: true, color: Colors.green),
                        ],
                      ),
                    ),

                    // Garis Putus-putus (Visual saja)
                    Row(
                      children: List.generate(30, (index) => Expanded(
                        child: Container(color: index % 2 == 0 ? Colors.transparent : Colors.grey, height: 2),
                      )),
                    ),

                    // Bagian QR Code (Untuk Boarding)
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          const Text("Scan Kode ini di Gate Stasiun", style: TextStyle(fontSize: 12, color: Colors.grey)),
                          const SizedBox(height: 10),
                          QrImageView(
                            data: bookingCode, // QR Code berisi Kode Booking unik
                            version: QrVersions.auto,
                            size: 150.0,
                          ),
                          const SizedBox(height: 10),
                          Text(bookingCode, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 3)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              icon: const Icon(Icons.home),
              label: const Text("KEMBALI KE BERANDA"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _ticketItem(String label, String value, {bool isBold = false, Color color = Colors.black, bool alignRight = false, bool alignLeft = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: alignRight ? CrossAxisAlignment.end : (alignLeft ? CrossAxisAlignment.start : CrossAxisAlignment.center),
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey),
          textAlign: alignRight ? TextAlign.right : (alignLeft ? TextAlign.left : TextAlign.center),),
          const SizedBox(height: 2),
          Text(
            value, 
            style: TextStyle(
              fontSize: 14, 
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: color
            ),
            textAlign: alignRight ? TextAlign.right : (alignLeft ? TextAlign.left : TextAlign.center),
          ),
        ],
      ),
    );
  }
}
