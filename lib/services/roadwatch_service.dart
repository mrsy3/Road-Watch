import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RoadWatchService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final SupabaseClient _supabase = Supabase.instance.client;

  // 1. Ambil UID user dari Firebase Auth
  String? get currentUid => _auth.currentUser?.uid;

  // 2. Upload foto ke Supabase Storage & kembalikan URL publiknya
  Future<String> uploadPhoto(File imageFile, String folder) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final path = '$folder/$fileName';

    await _supabase.storage
        .from('roadwatch-photos')
        .upload(path, imageFile, fileOptions: const FileOptions(upsert: true));

    return _supabase.storage.from('roadwatch-photos').getPublicUrl(path);
  }

  // 3. Simpan laporan baru ke tabel 'reports' Supabase
  Future<void> createReport({
    required String title,
    required String category,
    required String region,
    required String description,
    required double lat,
    required double lng,
    required File photoBefore,
  }) async {
    final uid = currentUid;
    if (uid == null) throw Exception('User belum login.');

    final photoUrl = await uploadPhoto(photoBefore, 'before');
    final code = 'RW-${DateTime.now().millisecond}';

    final inserted = await _supabase.from('reports').insert({
      'report_code': code,
      'title': title,
      'category': category,
      'region': region,
      'description': description,
      'latitude': lat,
      'longitude': lng,
      'photo_before_url': photoUrl,
      'status': 'Menunggu',
      'reporter_uid': uid,
    }).select().single();

    // Tambah langkah awal di timeline
    await _supabase.from('report_timelines').insert({
      'report_id': inserted['id'],
      'step_title': 'Laporan Diterima Sistem',
      'note': 'Dilaporkan oleh masyarakat melalui aplikasi RoadWatch.',
    });
  }

  // 4. Update laporan oleh Petugas (Wajib foto bukti untuk status Selesai)
  Future<void> completeReportByOfficer({
    required String reportId,
    required File photoAfter,
    required String note,
  }) async {
    final afterUrl = await uploadPhoto(photoAfter, 'after');

    await _supabase.from('reports').update({
      'photo_after_url': afterUrl,
      'status': 'Selesai',
      'officer_note': note,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', reportId);

    await _supabase.from('report_timelines').insert({
      'report_id': reportId,
      'step_title': 'Perbaikan Selesai',
      'note': note,
    });
  }
}