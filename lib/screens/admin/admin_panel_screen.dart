import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/app_models.dart';
import '../../services/roadwatch_service.dart';
import '../../widgets/quick_view_modal.dart';
import '../shared/report_detail_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  final AppUser user;
  final VoidCallback onLogout;
  const AdminPanelScreen({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final _service = RoadWatchService();
  int _tab = 0;
  bool _loading = true;
  List<ReportModel> _reports = [];
  List<AppUser> _officers = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _service.fetchReports(),
        _service.fetchOfficers(),
      ]);
      if (mounted) {
        setState(() {
          _reports = results[0] as List<ReportModel>;
          _officers = results[1] as List<AppUser>;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _assignDialog(ReportModel report) {
    final verified = _officers.where((o) => o.isVerified).toList();
    if (verified.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada petugas tervalidasi di tab Validasi Petugas.'),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Pilih Petugas Lapangan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            ...verified.map((o) => ListTile(
                  leading: const Icon(Icons.engineering),
                  title: Text(o.nama),
                  subtitle: Text(o.wilayahKerja ?? 'Babel'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await _service.assignOfficer(
                      reportId: report.id,
                      officerUid: o.firebaseUid,
                      officerName: o.nama,
                    );
                    _load();
                  },
                )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Validasi & Penugasan',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            Text('Admin Sistem • Provinsi Kep. Bangka Belitung',
                style: TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
              onPressed: widget.onLogout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _tab == 0
                ? ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _reports.length,
                    itemBuilder: (_, i) {
                      final r = _reports[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () => QuickViewModal.show(context, r),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(r.reportCode,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  Text(r.status,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.statusWaitText)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(r.title,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800)),
                              Text('${r.region} • ${r.category}',
                                  style: const TextStyle(
                                      fontSize: 12, color: AppTheme.textMuted)),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  OutlinedButton(
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ReportDetailScreen(report: r),
                                      ),
                                    ),
                                    child: const Text('Lihat'),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => _assignDialog(r),
                                      child: const Text('Tugaskan Petugas'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      );
                    },
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _officers.length,
                    itemBuilder: (_, i) {
                      final o = _officers[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppTheme.primarySlate,
                            child:
                                Icon(Icons.person, color: AppTheme.safetyAmber),
                          ),
                          title: Text(o.nama,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle:
                              Text('${o.wilayahKerja ?? 'Babel'} • ${o.email}'),
                          trailing: Switch(
                            value: o.isVerified,
                            activeThumbColor: const Color(0xFF16A34A),
                            onChanged: (val) async {
                              await _service.verifyOfficer(o.firebaseUid, val);
                              _load();
                            },
                          ),
                        ),
                      );
                    },
                  ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.assignment_outlined), label: 'Laporan Masuk'),
          NavigationDestination(
              icon: Icon(Icons.verified_user_outlined),
              label: 'Validasi Petugas'),
        ],
      ),
    );
  }
}