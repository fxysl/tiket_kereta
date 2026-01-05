import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart'; // Import QR
import '../models/train_route.dart';
import '../utils/currency_helper.dart';
import '../utils/ticket_generator.dart';
import 'ticket_result_page.dart';

class PaymentPage extends StatefulWidget {
  final String name;
  final TrainRoute tujuankereta;
  final int tiket;
  final int totalharga;

  const PaymentPage({
    super.key,
    required this.name,
    required this.tujuankereta,
    required this.tiket,
    required this.totalharga,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final TextEditingController _cashController = TextEditingController();
  String _selectedMethod = 'cash'; // 'cash' atau 'qris'
  bool _isLoading = false; // Efek loading saat bayar QRIS

  void _processPayment() async {
    int payAmount = 0;

    // LOGIKA PEMBAYARAN
    if (_selectedMethod == 'cash') {
      int? inputCash = int.tryParse(_cashController.text);
      if (inputCash == null || inputCash < widget.totalharga) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Uang tunai kurang!'), backgroundColor: Colors.red),
        );
        return;
      }
      payAmount = inputCash;

    } else {
      // Jika QRIS, dianggap pas
      payAmount = widget.totalharga;
      

      // Simulasi Loading (Pura-pura konek ke OVO/Gopay)
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 2)); // Tunggu 2 detik
      setState(() => _isLoading = false);
    }

     // 2. HITUNG KEMBALIAN (Pindahkan ke sini agar terbaca)
    int change = payAmount - widget.totalharga;

    // Generate Kode Tiket
    String newBookingCode = TicketGenerator.generateCode(
      widget.tujuankereta.kodekota, 
      widget.name
    );

    if (!mounted) return;

    // Pindah ke Halaman Tiket
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) {
          var ticketResultPage = TicketResultPage(
            bookingCode: newBookingCode,
            name: widget.name,
            route: widget.tujuankereta,
            tiket: widget.tiket,
            totalPrice: widget.totalharga,
            paymentMethod: _selectedMethod == 'cash' ? 'Tunai' : 'QRIS / E-Wallet',
            payAmount: payAmount,
            change: change,
          );
          return ticketResultPage;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Metode Pembayaran")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Info Total
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text("Total Tagihan Anda"),
                    const SizedBox(height: 5),
                    Text(
                      CurrencyHelper.formatRupiah(widget.totalharga),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Pilihan Metode Bayar
            const Align(alignment: Alignment.centerLeft, child: Text("Pilih Metode Bayar:", style: TextStyle(fontWeight: FontWeight.bold))),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text("Tunai"),
                    value: 'cash',
                    groupValue: _selectedMethod,
                    onChanged: (value) => setState(() => _selectedMethod = value!),
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text("QRIS"),
                    value: 'qris',
                    groupValue: _selectedMethod,
                    onChanged: (value) => setState(() => _selectedMethod = value!),
                  ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 10),

            // TAMPILAN BERDASARKAN PILIHAN
            if (_selectedMethod == 'cash') ...[
              // Tampilan Tunai
              TextField(
                controller: _cashController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Masukan Uang Tunai",
                  prefixText: "Rp ",
                  border: OutlineInputBorder(),
                  helperText: "Input nominal uang yang diterima dari pelanggan",
                ),
              ),
            ] else ...[
              // Tampilan QRIS
              Column(
                children: [
                  const Text("Scan QRIS ini untuk membayar:", style: TextStyle(fontSize: 14, color: Colors.grey)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(10)
                    ),
                    // Membuat QR Code Statis (Pura-pura QRIS)
                    child: QrImageView(
                      data: "PAY-KAI-${widget.totalharga}-${widget.name}",
                      version: QrVersions.auto,
                      size: 200.0,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text("NMID: ID1020003000400", style: TextStyle(fontSize: 10)),
                ],
              ),
            ],

            const SizedBox(height: 30),

            // Tombol Bayar
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedMethod == 'qris' ? Colors.green : Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(_selectedMethod == 'cash' ? "BAYAR SEKARANG" : "CEK STATUS PEMBAYARAN"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
