import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Instance global plugin notifikasi lokal
final FlutterLocalNotificationsPlugin notifikasiPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Konfigurasi Android — gunakan ikon bawaan aplikasi
  const pengaturanAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  // Konfigurasi iOS — minta izin alert, badge, dan sound
  const pengaturanIOS = DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  // Gabungkan pengaturan semua platform
  const pengaturanInit = InitializationSettings(
    android: pengaturanAndroid,
    iOS: pengaturanIOS,
  );

  // Inisialisasi plugin notifikasi
  try {
    await notifikasiPlugin.initialize(pengaturanInit);
  } catch (_) {
    debugPrint('Plugin notifikasi belum tersedia');
  }

  runApp(const AplikasiNotifikasi());
}

class AplikasiNotifikasi extends StatelessWidget {
  const AplikasiNotifikasi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Local Notification',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3F51B5),
        ),
        useMaterial3: true,
      ),
      home: const HalamanUtama(),
    );
  }
}

class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama>
    with SingleTickerProviderStateMixin {
  String _waktuTerakhir = '--:--:--';
  final List<String> _riwayat = [];

  // Kontrol animasi banner notifikasi
  late AnimationController _bannerCtrl;
  late Animation<Offset> _bannerSlide;
  String _pesanBanner = '';

  @override
  void initState() {
    super.initState();
    _bannerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _bannerSlide = Tween<Offset>(
      begin: const Offset(0, -1.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _bannerCtrl,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ));
  }

  @override
  void dispose() {
    _bannerCtrl.dispose();
    super.dispose();
  }

  /// Kirim notifikasi lokal saat FAB ditekan
  Future<void> _kirimNotifikasi() async {
    final sekarang = DateTime.now();
    final jam = sekarang.hour.toString().padLeft(2, '0');
    final menit = sekarang.minute.toString().padLeft(2, '0');
    final detik = sekarang.second.toString().padLeft(2, '0');
    final waktu = '$jam:$menit:$detik';
    final pesan = 'Anda menekan tombol pada waktu $waktu';

    // Detail notifikasi Android
    const detailAndroid = AndroidNotificationDetails(
      'kanal_notif_lokal',
      'Notifikasi Lokal',
      channelDescription: 'Kanal untuk notifikasi lokal tugas APB',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    // Detail notifikasi iOS
    const detailIOS = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const detailNotifikasi = NotificationDetails(
      android: detailAndroid,
      iOS: detailIOS,
    );

    // Tampilkan notifikasi via plugin
    try {
      await notifikasiPlugin.show(
        _riwayat.length,
        'Notifikasi Lokal',
        pesan,
        detailNotifikasi,
      );
    } catch (_) {
      debugPrint('Gagal menampilkan notifikasi');
    }

    // Update UI
    setState(() {
      _waktuTerakhir = waktu;
      _riwayat.insert(0, waktu);
      _pesanBanner = pesan;
    });

    // Tampilkan banner in-app
    _bannerCtrl.forward();
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) _bannerCtrl.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F8),
      appBar: AppBar(
        title: const Text(
          'Local Notification',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: tema.colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // Konten utama
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 80),
              child: Column(
                children: [
                  _buildKartuUtama(tema),
                  const SizedBox(height: 28),
                  _buildHeaderRiwayat(tema),
                  const SizedBox(height: 12),
                  _buildDaftarRiwayat(tema),
                ],
              ),
            ),
          ),

          // Banner notifikasi overlay
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SlideTransition(
              position: _bannerSlide,
              child: _buildBannerNotif(tema),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _kirimNotifikasi,
        tooltip: 'Kirim Notifikasi',
        backgroundColor: tema.colorScheme.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Kartu utama — ikon, instruksi, dan waktu terakhir
  Widget _buildKartuUtama(ThemeData tema) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tema.colorScheme.primaryContainer.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_active_rounded,
              size: 48,
              color: tema.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Tekan tombol + untuk\nmengirim notifikasi',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.grey[600], height: 1.5),
          ),
          const SizedBox(height: 24),
          Text(
            'WAKTU TERAKHIR',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[400],
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _waktuTerakhir,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: tema.colorScheme.primary,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  /// Header riwayat dengan badge jumlah
  Widget _buildHeaderRiwayat(ThemeData tema) {
    return Row(
      children: [
        Text(
          'Riwayat Notifikasi',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(width: 8),
        if (_riwayat.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: tema.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${_riwayat.length}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: tema.colorScheme.primary,
              ),
            ),
          ),
      ],
    );
  }

  /// Daftar riwayat notifikasi atau placeholder kosong
  Widget _buildDaftarRiwayat(ThemeData tema) {
    if (_riwayat.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(Icons.inbox_rounded, size: 40, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text(
              'Belum ada notifikasi',
              style: TextStyle(color: Colors.grey[400], fontSize: 14),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _riwayat.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, color: Colors.grey[100], indent: 56),
        itemBuilder: (context, index) {
          final waktu = _riwayat[index];
          return ListTile(
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: index == 0
                    ? tema.colorScheme.primary.withOpacity(0.1)
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: index == 0
                        ? tema.colorScheme.primary
                        : Colors.grey[500],
                  ),
                ),
              ),
            ),
            title: Text(
              'Waktu: $waktu',
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            ),
            subtitle: Text(
              'Anda menekan tombol pada waktu $waktu',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
            trailing: index == 0
                ? Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Baru',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4CAF50),
                      ),
                    ),
                  )
                : null,
          );
        },
      ),
    );
  }

  /// Banner notifikasi yang slide dari atas
  Widget _buildBannerNotif(ThemeData tema) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(14),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: tema.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.notifications_rounded,
                    color: tema.colorScheme.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Notifikasi Lokal',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Baru saja',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[400],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _pesanBanner,
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
