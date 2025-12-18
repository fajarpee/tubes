import 'package:flutter/material.dart';

class EdukasiScreen extends StatelessWidget {
  const EdukasiScreen({super.key});

  static final List<Map<String, String>> edukasiList = [
    {
      'title': 'Pentingnya Mengukur Lingkar Kepala Bayi',
      'category': 'Tumbuh Kembang',
      'excerpt':
      'Pengukuran lingkar kepala membantu memantau perkembangan otak bayi sejak dini.',
      'content':
      'Lingkar kepala merupakan indikator penting dalam menilai pertumbuhan otak bayi. '
          'Pengukuran rutin sejak usia 1 bulan hingga 60 bulan dapat membantu mendeteksi '
          'kelainan pertumbuhan lebih awal. Idealnya, pengukuran dilakukan setiap bulan '
          'dan dicatat secara konsisten.'
    },
    {
      'title': 'Gizi Seimbang untuk Bayi Usia 0–5 Tahun',
      'category': 'Gizi',
      'excerpt':
      'Asupan nutrisi yang tepat berperan besar dalam tumbuh kembang optimal.',
      'content':
      'Gizi seimbang terdiri dari karbohidrat, protein, lemak, vitamin, dan mineral. '
          'Pada bayi dan balita, kebutuhan gizi harus disesuaikan dengan usia dan tahap '
          'perkembangan. Pemberian ASI eksklusif dan MPASI yang tepat sangat dianjurkan.'
    },
    {
      'title': 'Kapan Harus Khawatir dengan Pertumbuhan Anak?',
      'category': 'Kesehatan',
      'excerpt':
      'Kenali tanda-tanda keterlambatan pertumbuhan sejak dini.',
      'content':
      'Setiap anak memiliki laju pertumbuhan yang berbeda. Namun, jika lingkar kepala '
          'atau parameter pertumbuhan lain berada jauh di bawah standar, orang tua '
          'disarankan untuk berkonsultasi dengan tenaga kesehatan.'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edukasi Gizi & Tumbuh Kembang'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: edukasiList.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = edukasiList[index];

          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EdukasiDetailScreen(data: item),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item['category']!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item['title']!,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item['excerpt']!,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class EdukasiDetailScreen extends StatelessWidget {
  final Map<String, String> data;

  const EdukasiDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(data['category']!),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data['title']!,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              data['content']!,
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
