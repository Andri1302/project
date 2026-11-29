import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../services/pharmacy_queue_service.dart';
import '../../services/firebase_service.dart';

class MedicineCalendarScreen extends StatefulWidget {
  final bool showAppBar;
  const MedicineCalendarScreen({super.key, this.showAppBar = true});

  @override
  State<MedicineCalendarScreen> createState() => _MedicineCalendarScreenState();
}

class _MedicineCalendarScreenState extends State<MedicineCalendarScreen> {
  final PharmacyQueueService _pharmacyService = PharmacyQueueService();

  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();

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
      'Desember',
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
      'Desember',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  Future<void> _confirmDoseTaken(
    String dateKey,
    String timeKey,
    String currentEntry,
  ) async {
    final medName = currentEntry.split(' - ')[0];
    final parts = timeKey.split('__');
    final medicineId = parts.last;
    final displayTime = parts.first;
    final uid = FirebaseService.auth.currentUser!.uid;
    await FirebaseService.database
        .ref('users/$uid/doseLogs/$dateKey/${medicineId}_$displayTime')
        .set({
          'medicineId': medicineId,
          'medicineName': medName,
          'time': displayTime,
          'status': 'taken',
          'updatedAt': ServerValue.timestamp,
        });
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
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
    final uid = FirebaseService.auth.currentUser!.uid;
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseService.database.ref('users/$uid/medicines').onValue,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.all(18),
            child: Text('Gagal memuat jadwal obat.'),
          );
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(18),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final schedule = <String, String>{};
        final records = snapshot.data!.snapshot.value;
        if (records is Map) {
          for (final row in records.entries) {
            if (row.value is! Map) continue;
            final medicine = Map<dynamic, dynamic>.from(row.value as Map);
            final start = DateTime.tryParse(
              '${medicine['tanggalMulai'] ?? ''}',
            );
            final end = DateTime.tryParse(
              '${medicine['tanggalSelesai'] ?? ''}',
            );
            final day = DateTime(
              _selectedDay.year,
              _selectedDay.month,
              _selectedDay.day,
            );
            if (start != null &&
                day.isBefore(DateTime(start.year, start.month, start.day)))
              continue;
            if (end != null &&
                day.isAfter(DateTime(end.year, end.month, end.day)))
              continue;
            final rawTimes = medicine['jamMinum'];
            if (rawTimes is! List) continue;
            for (final time in rawTimes) {
              schedule['${time}__${row.key}'] =
                  '${medicine['namaObat'] ?? 'Obat'} - Belum';
            }
          }
        }

        return StreamBuilder<DatabaseEvent>(
          stream: FirebaseService.database
              .ref('users/$uid/doseLogs/$selectedDateStr')
              .onValue,
          builder: (context, logsSnapshot) {
            final logs = logsSnapshot.data?.snapshot.value;
            if (logs is Map) {
              for (final log in logs.values) {
                if (log is! Map || log['status'] != 'taken') continue;
                final key = '${log['time']}__${log['medicineId']}';
                if (schedule.containsKey(key)) {
                  schedule[key] = '${log['medicineName']} - Sudah Diminum';
                }
              }
            }
            return _buildScheduleCard(selectedDateStr, schedule);
          },
        );
      },
    );
  }

  Widget _buildScheduleCard(
    String selectedDateStr,
    Map<String, String> schedule,
  ) {
    final isActivated = schedule.isNotEmpty;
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
                      style: const TextStyle(fontSize: 12, color: _greySub),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Display either Schedule Items or Empty Note matching screenshot
          if (schedule.isEmpty)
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
                    const Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 15,
                          color: Color(0xFFDE781E),
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Jadwal akan muncul setelah admin menambahkan obat untuk akun ini.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF9A3412),
                            ),
                          ),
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
                  .map(
                    (entry) => _buildScheduleItem(
                      selectedDateStr,
                      entry.key,
                      entry.value,
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildScheduleItem(String dateKey, String time, String status) {
    final displayTime = time.split('__').first;
    final bool isSudah = status.contains('Sudah');
    final medicineName = status.split(' - ')[0];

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
                  '$displayTime WIB â€¢ Instruksi: Terverifikasi Farmasi',
                  style: const TextStyle(fontSize: 11, color: _greySub),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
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
