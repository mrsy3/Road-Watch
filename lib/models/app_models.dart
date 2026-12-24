class AppUser {
  final String firebaseUid;
  final String nama;
  final String email;
  final String role; // 'masyarakat' | 'petugas' | 'admin'
  final String? wilayahKerja;
  final bool isVerified;

  AppUser({
    required this.firebaseUid,
    required this.nama,
    required this.email,
    required this.role,
    this.wilayahKerja,
    this.isVerified = true,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        firebaseUid: json['firebase_uid'] as String,
        nama: json['nama'] as String? ?? 'Pengguna',
        email: json['email'] as String? ?? '',
        role: json['role'] as String? ?? 'masyarakat',
        wilayahKerja: json['wilayah_kerja'] as String?,
        isVerified: json['is_verified'] as bool? ?? true,
      );
}

class ReportModel {
  final String id;
  final String reportCode;
  final String title;
  final String category;
  final String region;
  final String description;
  final double latitude;
  final double longitude;
  final String photoBeforeUrl;
  final String? photoAfterUrl;
  final String status; // 'Menunggu' | 'Diproses' | 'Selesai'
  final String? reporterUid;
  final String? assignedOfficerUid;
  final String? officerNote;
  final DateTime createdAt;

  ReportModel({
    required this.id,
    required this.reportCode,
    required this.title,
    required this.category,
    required this.region,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.photoBeforeUrl,
    this.photoAfterUrl,
    required this.status,
    this.reporterUid,
    this.assignedOfficerUid,
    this.officerNote,
    required this.createdAt,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) => ReportModel(
        id: json['id'] as String,
        reportCode: json['report_code'] as String? ?? 'RW-000',
        title: json['title'] as String? ?? '',
        category: json['category'] as String? ?? '',
        region: json['region'] as String? ?? '',
        description: json['description'] as String? ?? '',
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
        photoBeforeUrl: json['photo_before_url'] as String? ?? '',
        photoAfterUrl: json['photo_after_url'] as String?,
        status: json['status'] as String? ?? 'Menunggu',
        reporterUid: json['reporter_uid'] as String?,
        assignedOfficerUid: json['assigned_officer_uid'] as String?,
        officerNote: json['officer_note'] as String?,
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
      );
}

class TimelineItem {
  final String stepTitle;
  final String note;
  final DateTime createdAt;

  TimelineItem({
    required this.stepTitle,
    required this.note,
    required this.createdAt,
  });

  factory TimelineItem.fromJson(Map<String, dynamic> json) => TimelineItem(
        stepTitle: json['step_title'] as String? ?? '',
        note: json['note'] as String? ?? '',
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
      );
}