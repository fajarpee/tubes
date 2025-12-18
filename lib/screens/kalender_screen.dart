import 'package:flutter/material.dart';
import '../models/child.dart';
import '../models/growth.dart';
import '../services/growth_service.dart';
import '../data/child_data.dart';

class KalenderScreen extends StatefulWidget {
  const KalenderScreen({super.key});

  @override
  State<KalenderScreen> createState() => _KalenderScreenState();
}

class _KalenderScreenState extends State<KalenderScreen> {
  Child? selectedChild;
  List<Growth> _growths = [];
  final GrowthService _growthService = GrowthService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    selectedChild = ChildData.currentChild;
    if (selectedChild != null) _fetchGrowths();
  }

  Future<void> _fetchGrowths() async {
    if (selectedChild == null) return;

    setState(() => _isLoading = true);
    _growths = await _growthService.getGrowths(selectedChild!.id);
    setState(() => _isLoading = false);
  }

  /// Mengecek apakah bulan tertentu sudah diisi
  bool _isMeasured(int index) {
    // urut: bulan pertama = growth pertama, dst
    return index < _growths.length;
  }

  @override
  Widget build(BuildContext context) {
    final children = ChildData.childrenList;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Pengukuran'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Dropdown pilih bayi
            if (children.isNotEmpty)
              DropdownButton<Child>(
                value: selectedChild,
                items: children.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text(c.name),
                  );
                }).toList(),
                onChanged: (c) async {
                  setState(() {
                    selectedChild = c;
                  });
                  await _fetchGrowths(); // fetch growth baru
                },
              ),
            const SizedBox(height: 12),

            // Loading indicator
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              // Grid 1–60 bulan
              Expanded(
                child: GridView.builder(
                  itemCount: 60,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.2,
                  ),
                  itemBuilder: (context, index) {
                    final measured = _isMeasured(index);
                    final bulan = index + 1;

                    return InkWell(
                      onTap: () {
                        // bisa navigasi ke input/update growth bulan ini
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: measured ? Colors.green.shade50 : Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: measured ? Colors.green.shade300 : Colors.blue.shade200,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Bulan',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$bulan',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: measured ? Colors.green.shade100 : Colors.orange.shade100,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                measured ? 'Sudah diukur' : 'Belum diukur',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: measured ? Colors.green : Colors.orange,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
