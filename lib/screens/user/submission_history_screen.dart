import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../services/pharmacy_queue_service.dart';
import '../../widgets/submission_card.dart';

class SubmissionHistoryScreen extends StatefulWidget {
  final bool showAppBar;
  const SubmissionHistoryScreen({super.key, this.showAppBar = true});

  @override
  State<SubmissionHistoryScreen> createState() =>
      _SubmissionHistoryScreenState();
}

class _SubmissionHistoryScreenState extends State<SubmissionHistoryScreen> {
  final PharmacyQueueService _service = PharmacyQueueService();

  static const Color _primaryPinkRed = Color(0xFFE52557);
  static const Color _greySub = Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    _service.addListener(_onServiceUpdate);
  }

  void _onServiceUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _service.removeListener(_onServiceUpdate);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final submissions = _service.submissions;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Top-right soft pink background blob
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4EC).withOpacity(0.55),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Bottom-left soft pink curved blob
          Positioned(
            bottom: -50,
            left: -40,
            child: Container(
              width: 180,
              height: 160,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4EC).withOpacity(0.45),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(120),
                  bottomRight: Radius.circular(80),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
                    itemCount: submissions.length,
                    itemBuilder: (context, index) {
                      final submission = submissions[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SubmissionCard(
                          submission: submission,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.submissionDetail,
                              arguments: submission,
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Riwayat Pengajuan',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _primaryPinkRed,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Lihat status dan detail pengajuan Anda',
            style: TextStyle(
              fontSize: 12,
              color: _greySub,
            ),
          ),
        ],
      ),
    );
  }
}
