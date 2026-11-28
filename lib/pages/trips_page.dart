import 'package:flutter/material.dart';

import '../services/airbnb_api.dart';
import '../utils/app_colors.dart';
import '../widgets/empty_state.dart';

class TripsPage extends StatefulWidget {
  const TripsPage({
    super.key,
    required this.api,
    required this.isLoggedIn,
    required this.onLogin,
  });

  final AirbnbApi api;
  final bool isLoggedIn;
  final Future<void> Function() onLogin;

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  late Future<List<Map<String, dynamic>>> _bookings;

  @override
  void initState() {
    super.initState();
    _bookings = widget.api.getBookings();
  }

  @override
  void didUpdateWidget(covariant TripsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLoggedIn != widget.isLoggedIn) {
      _bookings = widget.api.getBookings();
    }
  }

  Future<void> _refresh() async {
    setState(() => _bookings = widget.api.getBookings());
    await _bookings;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isLoggedIn) {
      return EmptyState(
        title: 'Đăng nhập để xem chuyến đi',
        message: 'Tất cả thông tin đặt phòng sẽ xuất hiện tại đây.',
        icon: Icons.luggage_outlined,
        action: FilledButton(
          onPressed: widget.onLogin,
          style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
          child: const Text('Đăng nhập'),
        ),
      );
    }
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _bookings,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.coral),
          );
        }
        if (snapshot.hasError || (snapshot.data?.isEmpty ?? true)) {
          return EmptyState(
            title: 'Chưa có chuyến đi',
            message: 'Khi bạn đặt phòng, lịch trình sẽ được lưu ở đây.',
            icon: Icons.luggage_outlined,
            action: TextButton(
              onPressed: _refresh,
              child: const Text('Tải lại'),
            ),
          );
        }
        return RefreshIndicator(
          color: AppColors.coral,
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: snapshot.data!
                .map(
                  (booking) => Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const Icon(Icons.house_outlined),
                      title: Text('Phòng ${booking['maPhong'] ?? ''}'),
                      subtitle: Text(
                        '${booking['ngayDen'] ?? ''} – ${booking['ngayDi'] ?? ''}',
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }
}
