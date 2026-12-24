import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/app_models.dart';
import '../../services/roadwatch_service.dart';

class ReportDetailScreen extends StatefulWidget {
  final ReportModel report;
  const ReportDetailScreen({super.key, required this.report});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  final _service = RoadWatchService();
  late Future<List<TimelineItem>> _timelineFuture;

  @override
  void initState() {
    super.initState();
    _timelineFuture = _service.fetchTimelines(widget.report.id);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.report;
    return Scaffold(
      appBar: AppBar(title: Text('Detail Laporan #${r.reportCode}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dokumentasi Kondisi Jalan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900,
                    color: AppTheme.primarySlate)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _photoBox(
                    label: 'SEBELUM',
                    badgeColor: Colors.red.shade600,
                    imageUrl: r.photoBeforeUrl,
                    emptyText: 'Foto Awal',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _photoBox(
                    label: 'SESUDAH',
                    badgeColor: Colors.green.shade700,
                    imageUrl: r.photoAfterUrl,
                    emptyText: 'Menunggu bukti\nperbaikan petugas',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: r.status == 'Selesai'
                                ? AppTheme.statusDoneBg
                                : (r.status == 'Diproses'
                                    ? AppTheme.statusProcessBg
                                    : AppTheme.statusWaitBg),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            r.status,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: r.status == 'Selesai'
                                  ? AppTheme.statusDoneText
                                  : (r.status == 'Diproses'
                                      ? AppTheme.statusProcessText
                                      : AppTheme.statusWaitText),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(r.category,
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.textMuted)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(r.title,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(r.description.isEmpty ? '-' : r.description,
                        style: const TextStyle(color: Colors.black87)),
                    const Divider(height: 22),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 16, color: AppTheme.safetyAmber),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${r.region} (${r.latitude.toStringAsFixed(5)}, ${r.longitude.toStringAsFixed(5)})',
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.textMuted),
                          ),
                        ),
                      ],
                    ),
                    if (r.officerNote != null && r.officerNote!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Catatan Petugas: "${r.officerNote}"',
                          style: const TextStyle(
                              fontSize: 12, fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text('Riwayat Penanganan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900,
                    color: AppTheme.primarySlate)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.borderLight, width: 1),
                boxShadow: AppTheme.cardShadow,
              ),
              child: FutureBuilder<List<TimelineItem>>(
                future: _timelineFuture,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppTheme.safetyAmber,
                        ),
                      ),
                    );
                  }
                  final items = snap.data ?? [];
                  if (items.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(Icons.timeline_outlined, 
                            size: 48, color: AppTheme.textMuted.withOpacity(0.5)),
                          const SizedBox(height: 12),
                          const Text('Belum ada riwayat tambahan.',
                              style: TextStyle(color: AppTheme.textMuted,
                                  fontSize: 14)),
                        ],
                      ),
                    );
                  }
                  return Column(
                    children: items.asMap().entries.map((entry) {
                      final isLast = entry.key == items.length - 1;
                      final t = entry.value;
                      return Padding(
                        padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.statusDoneBg,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.check_circle,
                                  color: AppTheme.statusDoneText, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(t.stepTitle,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                          color: AppTheme.primarySlate)),
                                  const SizedBox(height: 4),
                                  Text(t.note,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          color: AppTheme.textMuted,
                                          height: 1.4)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoBox({
    required String label,
    required Color badgeColor,
    required String? imageUrl,
    required String emptyText,
  }) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: AppTheme.surfaceBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderLight, width: 1.5),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null && imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: AppTheme.surfaceBg,
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                        strokeWidth: 2.5,
                        color: AppTheme.safetyAmber,
                      ),
                    ),
                  );
                },
              ),
            )
          else
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      imageUrl == null ? Icons.image_not_supported_outlined : Icons.pending_outlined,
                      size: 36,
                      color: AppTheme.textMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      emptyText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}