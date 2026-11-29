class SubmissionModel {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String userPhone;
  final String userDateOfBirth;
  final String userGender;
  final String? prescriptionUrl;
  final String? consultationUrl;
  final String status;
  final String submissionDate;
  final String? assignedDoctor;
  final String? doctorNote;
  final String? adminNote;
  final String paymentStatus;
  final String? rejectionReason;
  final String? refundStatus;
  final String? queueId;
  final double totalAmount;
  final String? fileName;
  final String? fileSize;

  factory SubmissionModel.fromDatabase(String id, Map<dynamic, dynamic> data) {
    final rawStatus = '${data['statusResep'] ?? ''}';
    final status = switch (rawStatus) {
      'menunggu_tinjauan' => 'Menunggu Validasi Admin',
      'siap_dibayar' => 'Resep Disetujui',
      'disetujui' => 'Aman',
      'ditolak' => 'Ditolak',
      'diproses_apotek' => 'Diproses Apotek',
      'siap_diambil_atau_dikirim' => 'Siap Diambil / Dikirim',
      'selesai' => 'Selesai',
      _ => rawStatus.isEmpty ? 'Menunggu Validasi Admin' : rawStatus,
    };
    final rawPayment = '${data['statusPembayaran'] ?? ''}';
    final paymentStatus = switch (rawPayment) {
      'menunggu_verifikasi' => 'Menunggu Verifikasi',
      'menunggu_pembayaran' => 'Menunggu Pembayaran',
      'belum_bayar' => 'Menunggu Pembayaran',
      'lunas' => 'Lunas',
      'ditolak' => 'Ditolak',
      _ => rawPayment.isEmpty ? 'Belum Ada Pembayaran' : rawPayment,
    };
    final createdAt = data['createdAt'];
    final queueNumber = data['nomorAntrian'];
    final date = createdAt is num
        ? DateTime.fromMillisecondsSinceEpoch(createdAt.toInt())
              .toIso8601String()
        : '${data['submissionDate'] ?? ''}';
    return SubmissionModel(
      id: id,
      userId: '${data['userId'] ?? ''}',
      userName: '${data['userName'] ?? ''}',
      userEmail: '${data['userEmail'] ?? ''}',
      userPhone: '${data['userPhone'] ?? ''}',
      userDateOfBirth: '${data['userDateOfBirth'] ?? ''}',
      userGender: '${data['userGender'] ?? ''}',
      prescriptionUrl: data['imageBase64']?.toString(),
      status: status,
      submissionDate: date,
      paymentStatus: paymentStatus,
      rejectionReason: data['rejectionReason']?.toString(),
      queueId: queueNumber == null || int.tryParse('$queueNumber') == 0
          ? null
          : queueNumber.toString(),
      totalAmount: (data['totalTagihan'] as num?)?.toDouble() ?? 0,
      fileName: data['fileName']?.toString(),
      fileSize: data['fileSize']?.toString(),
    );
  }

  SubmissionModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userPhone,
    required this.userDateOfBirth,
    required this.userGender,
    this.prescriptionUrl,
    this.consultationUrl,
    required this.status,
    required this.submissionDate,
    this.assignedDoctor,
    this.doctorNote,
    this.adminNote,
    this.paymentStatus = 'Lunas',
    this.rejectionReason,
    this.refundStatus,
    this.queueId,
    this.totalAmount = 85000,
    this.fileName,
    this.fileSize,
  });

  SubmissionModel copyWith({
    String? status,
    String? paymentStatus,
    String? rejectionReason,
    String? refundStatus,
    String? adminNote,
    String? queueId,
    double? totalAmount,
    String? fileName,
    String? fileSize,
  }) {
    return SubmissionModel(
      id: id,
      userId: userId,
      userName: userName,
      userEmail: userEmail,
      userPhone: userPhone,
      userDateOfBirth: userDateOfBirth,
      userGender: userGender,
      prescriptionUrl: prescriptionUrl,
      consultationUrl: consultationUrl,
      status: status ?? this.status,
      submissionDate: submissionDate,
      assignedDoctor: assignedDoctor,
      doctorNote: doctorNote,
      adminNote: adminNote ?? this.adminNote,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      refundStatus: refundStatus ?? this.refundStatus,
      queueId: queueId ?? this.queueId,
      totalAmount: totalAmount ?? this.totalAmount,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
    );
  }
}
