import 'package:flutter/material.dart';
import '../models/train_route.dart';
import '../utils/currency_helper.dart';

class SeatSelectionScreen extends StatefulWidget {
  final String name;
  final TrainRoute selectedRoute;
  final int ticketCount;
  final int totalPassengers;
  final int adultCount;
  final int babyCount;
  final VoidCallback onBack;
  final Function(int) onContinue;

  const SeatSelectionScreen({
    super.key,
    required this.name,
    required this.selectedRoute,
    required this.ticketCount,
    required this.totalPassengers,
    required this.adultCount,
    required this.babyCount,
    required this.onBack,
    required this.onContinue,
  });

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  late List<SeatModel> seats;
  late List<int> selectedSeats;
  bool _showSummary = true;

  @override
  void initState() {
    super.initState();
    _initializeSeats();
    selectedSeats = [];
  }

  void _initializeSeats() {
    // Buat kursi dengan layout kereta: 2-Aisle-2 (4 kursi per baris x 10 baris = 40 kursi)
    seats = [];
    int seatNumber = 1;
    const int rows = 10;

    for (int i = 0; i < rows; i++) {
      // Sisi kiri: 2 kursi (A, B)
      for (int j = 0; j < 2; j++) {
        seats.add(
          SeatModel(
            number: seatNumber,
            isAvailable: seatNumber % 8 != 0, // Beberapa kursi sudah terpesan
            row: i,
            column: j,
            position: SeatPosition.left,
            seatLabel: String.fromCharCode(65 + j), // A, B
          ),
        );
        seatNumber++;
      }
      
      // Sisi kanan: 2 kursi (C, D)
      for (int j = 2; j < 4; j++) {
        seats.add(
          SeatModel(
            number: seatNumber,
            isAvailable: seatNumber % 8 != 0,
            row: i,
            column: j,
            position: SeatPosition.right,
            seatLabel: String.fromCharCode(65 + j), // C, D
          ),
        );
        seatNumber++;
      }
    }
  }

  int get totalPrice {
    return widget.selectedRoute.harga * selectedSeats.length;
  }

  void _toggleSeat(int seatNumber) {
    setState(() {
      if (selectedSeats.contains(seatNumber)) {
        selectedSeats.remove(seatNumber);
      } else {
        if (selectedSeats.length < widget.ticketCount) {
          selectedSeats.add(seatNumber);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Maksimal ${widget.ticketCount} kursi yang dapat dipilih'),
            ),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pilih Kursi"),
        backgroundColor: const Color.fromARGB(255, 241, 22, 22),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
      ),
      body: Column(
        children: [
          // Summary Harga (Collapsible)
          ExpansionTile(
            initiallyExpanded: _showSummary,
            onExpansionChanged: (value) {
              setState(() => _showSummary = value);
            },
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Ringkasan Harga",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  CurrencyHelper.formatRupiah(totalPrice),
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _summaryRow("Tujuan",
                        "${widget.selectedRoute.kodekota} - ${widget.selectedRoute.tujuankereta}"),
                    const SizedBox(height: 10),
                    _summaryRow("Kereta Api", widget.selectedRoute.namakereta),
                    const SizedBox(height: 10),
                    _summaryRow("Waktu Berangkat",
                        widget.selectedRoute.waktu.berangkat),
                    const SizedBox(height: 10),
                    _summaryRow("Kursi Dipilih", selectedSeats.toString()),
                    const Divider(height: 20),
                    _summaryRow(
                      "Rincian Penumpang",
                      "",
                      isBold: true,
                    ),
                    const SizedBox(height: 5),
                    _summaryRow(
                      "  • Dewasa (${widget.adultCount})",
                      CurrencyHelper.formatRupiah(widget.selectedRoute.harga * widget.adultCount),
                      isBold: false,
                    ),
                    const SizedBox(height: 5),
                    _summaryRow(
                      "  • Balita (${widget.babyCount}) - Gratis",
                      "Rp 0",
                      isBold: false,
                    ),
                    const Divider(height: 20),
                    _summaryRow(
                      "Harga Per Tiket",
                      CurrencyHelper.formatRupiah(widget.selectedRoute.harga),
                      isBold: false,
                    ),
                    const SizedBox(height: 5),
                    _summaryRow(
                      "Jumlah Tiket (Bayar)",
                      "${selectedSeats.length > 0 ? selectedSeats.length : widget.ticketCount} Tiket",
                      isBold: false,
                    ),
                    const Divider(height: 20),
                    _summaryRow(
                      "Total Harga",
                      CurrencyHelper.formatRupiah(totalPrice),
                      isBold: true,
                      color: Colors.green,
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Seat Selection Area
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Pilih Kursi Anda",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),

                  // Legenda
                  Row(
                    children: [
                      _legendItem(Colors.grey, "Terpesan"),
                      const SizedBox(width: 20),
                      _legendItem(Colors.white, "Tersedia"),
                      const SizedBox(width: 20),
                      _legendItem(Colors.green, "Dipilih"),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Info Kereta
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      border: Border.all(color: Colors.blue),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Tata Letak Kereta",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Kolom: A, B (Sisi Kiri) | C, D (Sisi Kanan)",
                          style: TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          "Aisle = Koridor untuk berjalan",
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Seat Grid
                  _buildSeatGrid(),

                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      "Kursi Dipilih: ${selectedSeats.length}/${widget.ticketCount}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Button
          Padding(
            padding: const EdgeInsets.all(15),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: selectedSeats.length == widget.ticketCount
                    ? () => widget.onContinue(totalPrice)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 241, 22, 22),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey,
                ),
                child: Text(
                  selectedSeats.length == widget.ticketCount
                      ? "LANJUT KE PEMBAYARAN"
                      : "Pilih ${widget.ticketCount - selectedSeats.length} Kursi Lagi",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeatGrid() {
    const int rows = 10;

    return Column(
      children: List.generate(rows, (rowIndex) {
        // Ambil kursi untuk baris ini
        List<SeatModel> rowSeats = seats.where((seat) => seat.row == rowIndex).toList();
        
        // Pisahkan kursi kiri dan kanan
        List<SeatModel> leftSeats = rowSeats.where((s) => s.position == SeatPosition.left).toList();
        List<SeatModel> rightSeats = rowSeats.where((s) => s.position == SeatPosition.right).toList();

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Kursi Sisi Kiri
              Row(
                children: leftSeats.map((seat) => _buildSeatWidget(seat)).toList(),
              ),
              
              // Aisle (Koridor)
              Container(
                width: 50,
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  border: Border.all(color: Colors.grey, width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text(
                    "AISLE",
                    style: TextStyle(fontSize: 9, color: Colors.grey),
                  ),
                ),
              ),
              
              // Kursi Sisi Kanan
              Row(
                children: rightSeats.map((seat) => _buildSeatWidget(seat)).toList(),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSeatWidget(SeatModel seat) {
    bool isSelected = selectedSeats.contains(seat.number);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: GestureDetector(
        onTap: (!seat.isAvailable) ? null : () => _toggleSeat(seat.number),
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: !seat.isAvailable
                ? Colors.grey
                : isSelected
                    ? Colors.green
                    : Colors.white,
            border: Border.all(
              color: !seat.isAvailable
                  ? Colors.grey
                  : isSelected
                      ? Colors.green
                      : Colors.black54,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              if (isSelected)
                BoxShadow(
                  color: Colors.green.withOpacity(0.5),
                  blurRadius: 8,
                  spreadRadius: 2,
                )
            ],
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  seat.seatLabel,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: !seat.isAvailable || isSelected
                        ? Colors.white
                        : Colors.black,
                  ),
                ),
                Text(
                  "${seat.number}",
                  style: TextStyle(
                    fontSize: 8,
                    color: !seat.isAvailable || isSelected
                        ? Colors.white
                        : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: Colors.black, width: 1),
          ),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _summaryRow(String label, String value,
      {bool isBold = true, Color color = Colors.black}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: Colors.grey,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: color,
            fontSize: isBold ? 14 : 12,
          ),
        ),
      ],
    );
  }
}

class SeatModel {
  final int number;
  final bool isAvailable;
  final int row;
  final int column;
  final SeatPosition position;
  final String seatLabel; // A, B, C, D

  SeatModel({
    required this.number,
    required this.isAvailable,
    required this.row,
    required this.column,
    required this.position,
    required this.seatLabel,
  });
}

enum SeatPosition { left, right }
