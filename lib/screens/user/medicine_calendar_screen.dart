import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../data/data.dart';
import '../../services/pharmacy_queue_service.dart';

class MedicineCalendarScreen extends StatefulWidget {
  final bool showAppBar;
  const MedicineCalendarScreen({super.key, this.showAppBar = true});

  @override
  State<MedicineCalendarScreen> createState() => _MedicineCalendarScreenState();
}

class _MedicineCalendarScreenState extends State<MedicineCalendarScreen> {
  final PharmacyQueueService _pharmacyService = PharmacyQueueService();

  // Default to 28 Oktober 2026 as shown in design reference
  DateTime _selectedDay = DateTime(2026, 10, 28);
  DateTime _focusedDay = DateTime(2026, 10, 28);

  // Local interactive schedule state map for user dose confirmations
  final Map<String, Map<String, String>> _dynamicSchedules = {
    '2026-10-28': {
      '07:00': 'Paracetamol 500 mg - Sudah Diminum',
      '13:00': 'Amoxicillin 500 mg - Belum',
      '19:00': 'Paracetamol 500 mg - Belum',
    },
    '2026-10-29': {
      '07:00': 'Paracetamol 500 mg - Belum',
      '09:00': 'Vitamin C 500 mg - Belum',
      '13:00': 'Amoxicillin 500 mg - Belum',
      '19:00': 'Paracetamol 500 mg - Belum',
    },
  };

  static const Color _primaryPinkRed = Color(0xFFE52557);
  static const Color _darkText = Color(0xFF1E293B);
  static const Color _greySub = Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    _pharmacyService.addListener(_onServiceUpdate);
  }

  void _onServiceUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _pharmacyService.removeListener(_onServiceUpdate);
    super.dispose();
  }

  String _formatIndonesianDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatMonthYear(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  void _confirmDoseTaken(String dateKey, String timeKey, String currentEntry) {
    final medName = currentEntry.split(' - ')[0];
    setState(() {
      _dynamicSchedules[dateKey]?[timeKey] = '$medName - Sudah Diminum';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Konfirmasi konsumsi $medName berhasil dicatat. (Catatan: Ini adalah pencatatan mandiri pengguna, bukan bukti medis langsung).',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.statusGreen,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Top-right soft pink decorative blob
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

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 14),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCalendarCard(),
                        const SizedBox(height: 16),
                        _buildScheduleSection(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 22,
                color: _primaryPinkRed,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Kalender & Jadwal Obat',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _primaryPinkRed,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: _primaryPinkRed,
                  size: 24,
                ),
                onPressed: () {
                  setState(() {
                    _focusedDay = DateTime(
                      _focusedDay.year,
                      _focusedDay.month - 1,
                    );
                  });
                },
              ),
              Text(
                _formatMonthYear(_focusedDay),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _darkText,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.chevron_right_rounded,
                  color: _primaryPinkRed,
                  size: 24,
                ),
                onPressed: () {
                  setState(() {
                    _focusedDay = DateTime(
                      _focusedDay.year,
                      _focusedDay.month + 1,
                    );
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Days of week bar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1F4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                Text('Min', style: _dowStyle),
                Text('Sen', style: _dowStyle),
                Text('Sel', style: _dowStyle),
                Text('Rab', style: _dowStyle),
                Text('Kam', style: _dowStyle),
                Text('Jum', style: _dowStyle),
                Text('Sab', style: _dowStyle),
              ],
            ),
          ),
          const SizedBox(height: 10),

          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            currentDay: DateTime(2026, 10, 28),
            headerVisible: false,
            daysOfWeekVisible: false,
            rowHeight: 44,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onPageChanged: (focusedDay) {
              setState(() {
                _focusedDay = focusedDay;
              });
            },
            calendarStyle: CalendarStyle(
              selectedDecoration: const BoxDecoration(
                color: _primaryPinkRed,
                shape: BoxShape.circle,
              ),
              selectedTextStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
              todayDecoration: BoxDecoration(
                color: isSameDay(_selectedDay, DateTime(2026, 10, 28))
                    ? _primaryPinkRed
                    : const Color(0xFFFFEDF2),
                shape: BoxShape.circle,
              ),
              todayTextStyle: TextStyle(
                color: isSameDay(_selectedDay, DateTime(2026, 10, 28))
                    ? Colors.white
                    : _primaryPinkRed,
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
              defaultTextStyle: const TextStyle(
                color: _darkText,
                fontWeight: FontWeight.w500,
                fontSize: 13.5,
              ),
              weekendTextStyle: const TextStyle(
                color: _darkText,
                fontWeight: FontWeight.w500,
                fontSize: 13.5,
              ),
              outsideTextStyle: const TextStyle(
                color: Color(0xFFCBD5E1),
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const TextStyle _dowStyle = TextStyle(
    color: _greySub,
    fontSize: 12,
    fontWeight: FontWeight.w600,
  );

  Widget _buildScheduleSection() {
    final selectedDateStr = DateFormat('yyyy-MM-dd').format(_selectedDay);

    // Retrieve either dynamic schedule or default schedule if activated
    final isActivated = _pharmacyService.isMedicineScheduleActivated;
    final Map<String, String>? schedule = isActivated
        ? (_dynamicSchedules[selectedDateStr] ??
            AppData.medicineSchedule[selectedDateStr])
        : AppData.medicineSchedule[selectedDateStr];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with capsule icon & date
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFEDF2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Transform.rotate(
                    angle: -0.785398, // -45 deg
                    child: const Icon(
                      Icons.medication_rounded,
                      color: _primaryPinkRed,
                      size: 22,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatIndonesianDate(_selectedDay),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _darkText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isActivated
                          ? 'Jadwal Konsumsi Obat (Aktif)'
                          : 'Jadwal Konsumsi Obat',
                      style: const TextStyle(
                        fontSize: 12,
                        color: _greySub,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Display either Schedule Items or Empty Note matching screenshot
          if (schedule == null || schedule.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: Color(0xFF94A3B8),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Tidak ada jadwal obat pada tanggal ini',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!isActivated) ...[
                    const SizedBox(height: 10),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 15,
                          color: Color(0xFFDE781E),
                        ),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: Text(
                            'Catatan: Pengingat minum obat akan aktif otomatis setelah Anda mengambil obat di apotek.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF9A3412),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            _pharmacyService.updateQueueStatus(
                              'PHA-2026-0042',
                              'Sudah Diambil',
                            );
                          },
                          child: const Text('Aktifkan Uji'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            )
          else
            Column(
              children: schedule.entries
                  .map((entry) => _buildScheduleItem(
                        selectedDateStr,
                        entry.key,
                        entry.value,
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildScheduleItem(String dateKey, String time, String status) {
    final bool isSudah = status.contains('Sudah');
    final Color statusColor = isSudah
        ? AppTheme.statusGreen
        : (status.contains('Terlewat')
            ? AppTheme.statusRed
            : const Color(0xFFDE781E));

    final medicineName = status.split(' - ')[0];
    final medicineStatus = status.split(' - ')[1];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSudah
              ? AppTheme.statusGreen.withOpacity(0.2)
              : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEDF2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.access_time_rounded,
              color: _primaryPinkRed,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medicineName,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
                Text(
                  '$time WIB • Instruksi: Terverifikasi Farmasi',
                  style: const TextStyle(
                    fontSize: 11,
                    color: _greySub,
                  ),
                ),
              ],
            ),
          ),
          if (isSudah)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.statusGreen.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Sudah Diminum',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.statusGreen,
                ),
              ),
            )
          else
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryPinkRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: const Size(0, 30),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => _confirmDoseTaken(dateKey, time, status),
              child: const Text(
                'Sudah Diminum',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }
}
