import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sigizi/models/who.dart';
import 'package:sigizi/screens/add_child_screen.dart';
import 'package:sigizi/services/who_service.dart';
import 'package:sigizi/widgets/growth_chart.dart';

import '../data/child_data.dart';
import '../models/child.dart';
import '../models/growth.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  final Color primaryBlue = const Color(0xFF254EDB);
  final Color secondaryOrange = const Color(0xFFFFAE00);

  bool _isLoadingChildren = true;
  Growth? _lastGrowth;
  List<Growth> _growthData = [];
  List<WhoData> _whoBerat = [];
  List<WhoData> _whoPanjang = [];
  List<WhoData> _whoKepala = [];

Future<void> _loadChartData(Child? child) async {
  if (ChildData.currentChild == null && child == null) return;
  
  if(child != null) {
    ChildData.currentChild = child;
  }
  final childId = ChildData.currentChild!.id;
  final gender = ChildData.currentChild!.gender;

  final growths = await loadChildGrowth(childId);
  final whoBerat = await WhoService.loadBerat(gender);
  final whoPanjang = await WhoService.loadTinggi(gender);
  final whoKepala = await WhoService.loadKepala(gender);

  setState(() {
    _growthData = growths;
    _whoBerat = whoBerat;
    _whoPanjang = whoPanjang;
    _whoKepala = whoKepala;
  });
}

  @override
  void initState() {
    super.initState();
    _loadChildren();
  }

  Future<void> _loadChildren() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('children')
        .get();

    ChildData.childrenList = snapshot.docs.map((doc) {
      final data = doc.data();
      return Child(
        id: doc.id,
        name: data['name'] ?? '',
        birthDate: DateTime.parse(data['birthDate']),
        gender: data['gender'] ?? 'L',
      );
    }).toList();

    setState(() {
      _isLoadingChildren = false;
      if (ChildData.childrenList.isNotEmpty && ChildData.currentChild == null) {
        ChildData.currentChild = ChildData.childrenList.first;
      }
    });

    _loadChartData(null);

    // Load growth terakhir untuk bayi aktif
    if (ChildData.currentChild != null) {
      _loadLastGrowth(ChildData.currentChild!.id);
    }
  }

  Future<void> _loadLastGrowth(String childId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    var snapshot = await FirebaseFirestore.instance
      .collection('growths').get();
  
    var result = snapshot.docs
        .map((doc) => Growth.fromMap(doc.data(), doc.id))
        .where((g) => g.childId == childId)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    if (result.isNotEmpty) {
      final data = result[result.length - 1];

      setState(() {
        _lastGrowth = data;
      });
    } else {
      setState(() {
        _lastGrowth = null;
      });
    }
  }

  int _usia(DateTime birth) {
    return DateTime.now().difference(birth).inDays;
  }

  Future<List<Growth>> loadChildGrowth(String childId) async {
    final snapshot = await FirebaseFirestore.instance.collection('growths').get();
    final data = snapshot.docs
        .map((doc) => Growth.fromMap(doc.data(), doc.id))
        .where((g) => g.childId == childId)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return data;
  }

  @override
  Widget build(BuildContext context) {
    final childrens = ChildData.childrenList;

    return RefreshIndicator(
      onRefresh: () async {
        await _loadChildren();
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        body: _isLoadingChildren
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  children: [
                    _buildHeader(childrens, context),
                    const SizedBox(height: 18),
                    _buildSummaryRow(),
                    const SizedBox(height: 25),
                    _buildChartContainer(),
                    const SizedBox(height: 40),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHeader(List<Child> children, BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 45, 20, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: const [Color(0xFF3E5CF7), Color(0xFF254EDB)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Halo King!",
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 32),
          const Text(
            "Profil Anak",
            style: TextStyle(fontSize: 18, color: Colors.white),
          ),
          const SizedBox(height: 12),
          _buildProfileCard(children, context),
        ],
      ),
    );
  }

  Widget _buildProfileCard(List<Child> children, BuildContext context) {
    if (children.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: Row(
          children: [
            Image.asset("assets/bayi_home.jpg", height: 70),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Kamu belum punya profil anak",
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: 100,
                    height: 30,
                    child: ElevatedButton(
                      onPressed: () async {
                        final user = FirebaseAuth.instance.currentUser;
                        if (user != null) {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddChildScreen(userId: user.uid),
                            ),
                          );

                          // result bisa berupa true kalau data berhasil ditambahkan
                          if (result == true) {
                            // reload data anak
                            _loadChildren();
                          }
                        }
                      },
                      child: const Icon(Icons.add, size: 16),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      );
    }

    final activeIndex = children.indexWhere((c) => ChildData.currentChild?.id == c.id);
    int currentIndex = activeIndex >= 0 ? activeIndex : 0;
    final activeChild = children[currentIndex];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset("assets/bayi_home.jpg", height: 70),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activeChild.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                Text(activeChild.gender == "L" ? "Laki-laki" : "Perempuan"),
                Text("Usia: ${_usia(activeChild.birthDate)} hari"),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    currentIndex = (currentIndex + 1) % children.length;
                    ChildData.currentChild = children[currentIndex];
                    _loadChartData(children[currentIndex]);

                  });
                  _loadLastGrowth(children[currentIndex].id);
                },
                icon: const Icon(Icons.refresh, size: 20),
                tooltip: "Ganti bayi",
              ),
              const SizedBox(height: 4),
              IconButton(
                onPressed: () {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user != null) {
                    Navigator.pushNamed(context, "/add_child", arguments: user.uid);
                  }
                },
                icon: const Icon(Icons.add, size: 20),
                tooltip: "Tambah bayi",
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSummaryRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _summaryCard(index: 0, label: "Berat", value: _lastGrowth != null ? "${_lastGrowth!.weight} kg" : "~ kg", icon: "assets/berat.svg"),
            SizedBox(width: 10),
            _summaryCard(index: 1, label: "Tinggi", value: _lastGrowth != null ? "${_lastGrowth!.height} cm" : "~ cm", icon: "assets/tinggi.svg"),
            SizedBox(width: 10),
            _summaryCard(index: 2, label: "L. Kepala", value: _lastGrowth != null ? "${_lastGrowth!.headCirc} cm" : "~ cm", icon: "assets/head.svg"),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard({required int index, required String label, required String value, required String icon}) {
    final active = selectedIndex == index;

    return GestureDetector(
      onTap: () => setState(() => selectedIndex = index),
      child: Container(
        width: 115,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? secondaryOrange.withOpacity(.2) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: active ? secondaryOrange : Colors.grey.shade300, width: active ? 2 : 1),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 3))],
        ),
        child: Column(
          children: [
            Container(
              height: 40,
              width: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: active ? secondaryOrange.withOpacity(.6) : Colors.grey.shade100,
              ),
              child: Center(child: SvgPicture.asset(icon, height: 24)),
            ),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            Text(value, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
          ],
        ),
      ),
    );
  }

  Widget _buildChartContainer() {
    if (ChildData.currentChild == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          height: 370,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: const Center(child: Text("Grafik WHO akan tampil di sini", style: TextStyle(color: Colors.black54))),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16), 
      child: GrowthCharts(
        index: selectedIndex,
        growths: _growthData,         // dari Firebase
        whoWeight: _whoBerat,     // dari JSON WHO berat
        whoHeight: _whoPanjang,     // dari JSON WHO panjang
        whoHead: _whoKepala,         // dari JSON WHO kepala
      ),
    );
    // return Padding(
    //   padding: const EdgeInsets.symmetric(horizontal: 16),
    //   child: Column(
    //     children: [
    //       GrowthChart(
    //         // title: "Berat Badan (kg)",
    //         growths: _growthData,
    //         whoData: _whoBerat,
    //         type: "weight",
    //       ),
    //       const SizedBox(height: 20),
    //       GrowthChart(
    //         // title: "Panjang/Tinggi Badan (cm)",
    //         growths: _growthData,
    //         whoData: _whoPanjang,
    //         type: "height",
    //       ),
    //       const SizedBox(height: 20),
    //       GrowthChart(
    //         // title: "Lingkar Kepala (cm)",
    //         growths: _growthData,
    //         whoData: _whoKepala,
    //         type: "head",
    //       ),
    //     ],
    //   ),
    // );
  }

}
