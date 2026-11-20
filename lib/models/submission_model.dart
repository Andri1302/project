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
