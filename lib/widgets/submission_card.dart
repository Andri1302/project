import 'package:flutter/material.dart';
import '../models/submission_model.dart';

class SubmissionCard extends StatelessWidget {
  final SubmissionModel submission;
  final VoidCallback onTap;
  final bool showChevron;

  const SubmissionCard({
    super.key,
    required this.submission,
    required this.onTap,
    this.showChevron = true,
  });

  static const Color _primaryPinkRed = Color(0xFFE52557);
  static const Color _darkText = Color(0xFF1E293B);
  static const Color _greySub = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    final bool isAman = submission.status == 'Aman';
    final bool isPerluRevisi = submission.status.contains('Revisi') ||
        submission.status.contains('Tidak Aman');

    // Icon background & color
    final Color iconBg =
        isAman ? const Color(0xFFEBFBF2) : const Color(0xFFFFEDF2);
    final Color iconColor =
        isAman ? const Color(0xFF16A34A) : _primaryPinkRed;

    // Badge background & color
    final Color badgeBg = isAman
        ? const Color(0xFFEBFBF2)
        : (isPerluRevisi
            ? const Color(0xFFFFEAEA)
            : const Color(0xFFFFF3DB));
    final Color badgeTextColor = isAman
        ? const Color(0xFF16A34A)
        : (isPerluRevisi
            ? const Color(0xFFE11D48)
            : const Color(0xFFD97706));

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Document Icon Container
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.description_rounded,
                      color: iconColor,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Middle Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              'Pengajuan #${submission.id}',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: _darkText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                submission.status,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: badgeTextColor,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        submission.userName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: _greySub,
                        ),
                      ),
                      if (submission.queueId != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          'Nomor antrean obat: ${submission.queueId}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                      ],
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 13,
                            color: Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            submission.submissionDate,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: _greySub,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                if (showChevron) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF94A3B8),
                    size: 20,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
