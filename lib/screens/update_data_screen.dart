import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/child.dart';
import '../models/growth.dart';
import '../services/child_service.dart';
import '../services/growth_service.dart';

class UpdateDataScreen extends StatefulWidget {
  const UpdateDataScreen({super.key});

  @override
  State<UpdateDataScreen> createState() => _UpdateDataScreenState();
}

class _UpdateDataScreenState extends State<UpdateDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _headController = TextEditingController();

  final Color primaryBlue = const Color(0xFF254EDB);
  final Color secondaryOrange = const Color(0xFFFFAE00);

  final ChildService _childService = ChildService();
  final GrowthService _growthService = GrowthService();

  List<Child> _children = [];
  Child? _selectedChild;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadChildren();
  }

  Future<void> _loadChildren() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final children = await _childService.getChildren(user.uid);
    setState(() {
      _children = children;
      if (children.isNotEmpty) _selectedChild = children[0];
    });
  }

  void _saveData() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedChild == null) return;

    setState(() => _isLoading = true);

    final growth = Growth(
      childId: _selectedChild!.id,
      date: DateTime.now(),
      weight: double.parse(_weightController.text),
      height: double.parse(_heightController.text),
      headCirc: double.parse(_headController.text),
    );

    try {
      await _growthService.addGrowth(_selectedChild!.id, growth);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: primaryBlue,
          content: const Text("Data perkembangan berhasil disimpan!"),
        ),
      );

      _weightController.clear();
      _heightController.clear();
      _headController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("Gagal menyimpan: $e"),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildField(String label, TextEditingController ctrl) {
    return TextFormField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: primaryBlue),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: primaryBlue, width: 2),
        ),
        border: OutlineInputBorder(
          borderSide: BorderSide(color: primaryBlue),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return "$label tidak boleh kosong";
        if (double.tryParse(v) == null) return "Masukkan angka yang valid";
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Update Perkembangan"),
        backgroundColor: primaryBlue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: _children.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // Dropdown pilih anak + tombol tambah
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<Child>(
                            value: _selectedChild,
                            items: _children.map((c) {
                              return DropdownMenuItem(
                                value: c,
                                child: Text(c.name),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedChild = val),
                            decoration: const InputDecoration(
                              labelText: "Pilih Anak",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 50,
                          width: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              final user = FirebaseAuth.instance.currentUser;
                              if (user != null) {
                                Navigator.pushNamed(
                                  context,
                                  "/add_child",
                                  arguments: user.uid,
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Icon(Icons.add),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildField("Berat Badan (kg)", _weightController),
                    const SizedBox(height: 20),
                    _buildField("Tinggi/Panjang Badan (cm)", _heightController),
                    const SizedBox(height: 20),
                    _buildField("Lingkar Kepala (cm)", _headController),
                    const SizedBox(height: 40),
                    SizedBox(
                      height: 55,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: secondaryOrange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                                "Simpan Perkembangan",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                      ),
                    )
                  ],
                ),
              ),
      ),
    );
  }
}
