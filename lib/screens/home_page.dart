import 'package:flutter/material.dart';
import '../models/train_route.dart';
import '../services/kai_api_service.dart';
import 'payment_page.dart';
import 'welcome_screen.dart';
import 'seat_selection_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _adultController = TextEditingController(text: '1');
  final TextEditingController _babyController = TextEditingController(text: '0');
  final PageController _pageController = PageController();
  
  // Mengambil data dari Service
  final List<TrainRoute> routes = keretasercivice.getRoutes();
  
  TrainRoute? _selectedRoute;
  DateTime? _selectedDate;

  int get totalPassengers {
    int adult = int.tryParse(_adultController.text) ?? 0;
    int baby = int.tryParse(_babyController.text) ?? 0;
    return adult + baby;
  }

  int get totalPayablePassengers {
    int adult = int.tryParse(_adultController.text) ?? 0;
    return adult; // Hanya dewasa yang membayar
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _processBooking() {
    if (_nameController.text.isEmpty || 
        _selectedRoute == null || 
        _selectedDate == null ||
        totalPassengers <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap lengkapi semua data!')),
      );
      return;
    }

    if (totalPayablePassengers <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimal ada 1 dewasa yang membayar')),
      );
      return;
    }

    // Pindah ke halaman pemilihan kursi
    _pageController.animateToPage(
      2,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _goToPayment(int totalPrice) {
    int tiket = totalPayablePassengers;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentPage(
          name: _nameController.text,
          tujuankereta: _selectedRoute!,
          tiket: tiket,
          totalharga: totalPrice,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _adultController.dispose();
    _babyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {});
        },
        physics: const NeverScrollableScrollPhysics(), // Prevent swipe, use buttons
        children: [
          // Page 1: Welcome Screen
          WelcomeScreen(
            onOrderPressed: () {
              _pageController.animateToPage(
                1,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
          ),

          // Page 2: Booking Form
          Scaffold(
            appBar: AppBar(
              title: const Text("KAI POLTEK CIREBON"),
              backgroundColor: const Color.fromARGB(255, 241, 22, 22),
              foregroundColor: Colors.white,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  _pageController.animateToPage(
                    0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Halo, Mau ke mana hari ini?",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: "Nama Pemesan",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 20),

                  DropdownButtonFormField<TrainRoute>(
                    decoration: const InputDecoration(
                      labelText: "Pilih Tujuan",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.train),
                    ),
                    initialValue: _selectedRoute,
                    items: routes.map((TrainRoute route) {
                      return DropdownMenuItem<TrainRoute>(
                        value: route,
                        child: Text(
                          "${route.tujuankereta}",
                          style: const TextStyle(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (TrainRoute? newValue) {
                      setState(() {
                        _selectedRoute = newValue;
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  DropdownButtonFormField<TrainRoute>(
                    decoration: const InputDecoration(
                      labelText: "Pilih Waktu Keberangkatan",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.access_time),
                    ),
                    items: routes.map((TrainRoute route) {
                      return DropdownMenuItem<TrainRoute>(
                        value: route,
                        child: Text(
                          "${route.waktu.berangkat}",
                          style: const TextStyle(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (TrainRoute? newValue) {
                      
                    },
                  ),
                  const SizedBox(height: 20),

                  // Tanggal Pemberangkatan
                  GestureDetector(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, color: Colors.red),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Tanggal Pemberangkatan",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  _selectedDate != null
                                      ? "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}"
                                      : "Pilih Tanggal",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Rincian Penumpang
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      border: Border.all(color: Colors.blue),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Rincian Penumpang",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 15),
                        // Dewasa
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Icon(Icons.person, size: 20, color: Colors.blue.shade700),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Dewasa",
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                      ),
                                      const Text(
                                        "(Usia 3 tahun ke atas)",
                                        style: TextStyle(fontSize: 11, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 80,
                              child: TextField(
                                controller: _adultController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                ),
                                onChanged: (value) {
                                  setState(() {});
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        // Balita
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Icon(Icons.child_care, size: 20, color: Colors.pink.shade600),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Balita",
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                      ),
                                      const Text(
                                        "(Usia di bawah 3 tahun - Gratis)",
                                        style: TextStyle(fontSize: 11, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 80,
                              child: TextField(
                                controller: _babyController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                ),
                                onChanged: (value) {
                                  setState(() {});
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Total Penumpang",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                "$totalPassengers orang",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _processBooking,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text(
                        "PILIH KURSI",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Page 3: Seat Selection Screen
          if (_selectedRoute != null)
            SeatSelectionScreen(
              name: _nameController.text,
              selectedRoute: _selectedRoute!,
              ticketCount: totalPayablePassengers,
              totalPassengers: totalPassengers,
              adultCount: int.tryParse(_adultController.text) ?? 0,
              babyCount: int.tryParse(_babyController.text) ?? 0,
              onBack: () {
                _pageController.animateToPage(
                  1,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              onContinue: _goToPayment,
            )
          else
            Scaffold(
              appBar: AppBar(
                title: const Text("Pilih Kursi"),
                backgroundColor: const Color.fromARGB(255, 241, 22, 22),
              ),
              body: const Center(
                child: Text("Silakan isi form terlebih dahulu"),
              ),
            ),
        ],
      ),
    );
  }
}
