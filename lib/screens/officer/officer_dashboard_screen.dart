import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../models/app_models.dart';
import '../../services/roadwatch_service.dart';
import '../../widgets/quick_view_modal.dart';
import '../shared/report_detail_screen.dart';

class OfficerDashboardScreen extends StatefulWidget {
  final AppUser user;
  final VoidCallback onLogout;
  const OfficerDashboardScreen({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  State<OfficerDashboardScreen> createState() => _OfficerDashboardScreenState();
}

class _OfficerDashboardScreenState extends State<OfficerDashboardScreen> {
  final _service = RoadWatchService();
  final _picker = ImagePicker();
  bool _loading = true;
  List<ReportModel> _tasks = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await _service.fetchReports(
        assignedOfficerUid: widget.user.firebaseUid,
      );
      if (mounted) setState(() => _tasks = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openUpdateSheet(ReportModel report) {
    String status = report.status == 'Menunggu' ? 'Diproses' : report.status;
    final noteCtrl = TextEditingController(text: report.officerNote ?? '');
    File? proofFile;
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Update: ${report.title}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: ['Diproses', 'Selesai']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setModal(() => status = v ?? status),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () async {
                    final img = await _picker.pickImage(
                      source: ImageSource.camera,
                      imageQuality: 75,
                      maxWidth: 1280,
                    );
                    if (img != null) setModal(() => proofFile = File(img.path));
                  },
                  child: Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF16A34A),
                        width: 1.2,
                      ),
                    ),
                    child: proofFile != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(proofFile!, fit: BoxFit.cover),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt_outlined,
                                  color: Color(0xFF15803D)),
                              SizedBox(height: 4),
                              Text(
                                'Unggah Foto Bukti Perbaikan (Wajib untuk Selesai)',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF166534),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Tanggapan Petugas',
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: saving
                      ? null
                      : () async {
                          setModal(() => saving = true);
                          try {
                            await _service.updateReportProgress(
                              reportId: report.id,
                              status: status,
                              note: noteCtrl.text,
                              photoAfter: proofFile,
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                            _load();
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.toString().replaceAll('Exception: ', ''),
                                ),
                              ),
                            );
                          } finally {
                            setModal(() => saving = false);
                          }
                        },
                  child: saving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Simpan & Publikasikan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tindak Lanjut Laporan',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            Text(
              'Petugas • ${widget.user.wilayahKerja ?? 'Bangka Belitung'}',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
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
            : _tasks.isEmpty
                ? const Center(
                    child: Text('Belum ada tugas yang ditugaskan admin.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _tasks.length,
                    itemBuilder: (_, i) {
                      final r = _tasks[i];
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
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.statusProcessText)),
                                  Text(r.status,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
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
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              ReportDetailScreen(report: r),
                                        ),
                                      ),
                                      child: const Text('Detail'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => _openUpdateSheet(r),
                                      child: const Text('Update'),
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
                  ),
      ),
    );
  }
}