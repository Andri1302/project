import 'package:flutter/material.dart';
import '../models/medicine_model.dart';

class MedicineCard extends StatelessWidget {
  final MedicineModel medicine;
  final VoidCallback onTap;
  final bool showHighlight;

  const MedicineCard({
    super.key,
    required this.medicine,
    required this.onTap,
    this.showHighlight = false,
  });

  static const Color _primaryPinkRed = Color(0xFFE52557);
  static const Color _darkText = Color(0xFF1E293B);
  static const Color _greySub = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    final bool isCapsule = medicine.type.toLowerCase().contains('kapsul') ||
        medicine.name.toLowerCase().contains('vitamin');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Red left highlight strip (e.g. for first item / active item)
              if (showHighlight)
                Container(
                  width: 4,
                  decoration: const BoxDecoration(
                    color: _primaryPinkRed,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                    ),
                  ),
                ),
              // Main card body
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              // Icon container in soft pink
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFEDF2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: isCapsule
                                      ? Transform.rotate(
                                          angle: -0.785398, // -45 deg
                                          child: const Icon(
                                            Icons.medication_rounded,
                                            color: _primaryPinkRed,
                                            size: 24,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.add_box_rounded,
                                          color: _primaryPinkRed,
                                          size: 24,
                                        ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      medicine.name,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                        color: _darkText,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      medicine.dosage,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: _greySub,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // "Aktif" / "Selesai" pill badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: medicine.isActive
                                      ? const Color(0xFFE6F9EE)
                                      : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  medicine.isActive ? 'Aktif' : 'Selesai',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: medicine.isActive
                                        ? const Color(0xFF16A34A)
                                        : _greySub,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFF94A3B8),
                                size: 20,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Frequency and times row
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                size: 14,
                                color: _primaryPinkRed,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${medicine.frequency}x sehari',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: _greySub,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Container(
                                height: 12,
                                width: 1,
                                color: const Color(0xFFE2E8F0),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 10),
                              ),
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 13,
                                color: _primaryPinkRed,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  medicine.times.join(' - '),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: _greySub,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
