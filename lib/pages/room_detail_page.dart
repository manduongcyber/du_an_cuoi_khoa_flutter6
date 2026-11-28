import 'package:flutter/material.dart';

import '../services/airbnb_api.dart';
import '../utils/app_colors.dart';
import '../utils/room_data.dart';
import '../widgets/stay_image.dart';

class RoomDetailPage extends StatefulWidget {
  const RoomDetailPage({
    super.key,
    required this.api,
    required this.room,
    required this.isSaved,
    required this.onSave,
    required this.isLoggedIn,
    required this.onLogin,
  });
  final AirbnbApi api;
  final Map<String, dynamic> room;
  final bool isSaved;
  final VoidCallback onSave;
  final bool isLoggedIn;
  final Future<void> Function() onLogin;

  @override
  State<RoomDetailPage> createState() => _RoomDetailPageState();
}

class _RoomDetailPageState extends State<RoomDetailPage> {
  late Map<String, dynamic> _room = widget.room;
  late Future<List<Map<String, dynamic>>> _reviews;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _saved = widget.isSaved;
    _reviews = widget.api.getReviews(roomId(_room));
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    try {
      final details = await widget.api.getRoom(roomId(_room));
      if (mounted) setState(() => _room = {..._room, ...details});
    } catch (_) {
      // The card already contains enough information to show the detail page.
    }
  }

  Future<void> _reserve() async {
    if (!widget.isLoggedIn || widget.api.currentUserId == null) {
      await widget.onLogin();
      if (!mounted || widget.api.currentUserId == null) return;
    }
    final booking = await showModalBottomSheet<_BookingSelection>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _BookingSheet(),
    );
    if (booking == null || !mounted) return;
    try {
      await widget.api.book(
        roomId: roomId(_room),
        checkIn: booking.checkIn,
        checkOut: booking.checkOut,
        guests: booking.guests,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đặt phòng thành công!')));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _writeReview() async {
    if (widget.api.currentUserId == null) {
      await widget.onLogin();
      if (!mounted || widget.api.currentUserId == null) return;
    }
    final result = await showDialog<(String, int)>(
      context: context,
      builder: (_) => const _ReviewDialog(),
    );
    if (result == null) return;
    await _sendReview(result.$1, result.$2);
  }

  Future<void> _sendReview(String text, int rating) async {
    try {
      await widget.api.postReview(
        roomId: roomId(_room),
        text: text,
        rating: rating,
      );
      if (!mounted) return;
      setState(() => _reviews = widget.api.getReviews(roomId(_room)));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã gửi đánh giá.')));
    } catch (error) {
      if (_isUserTokenError(error) && mounted) {
        widget.api.clearSession();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Phiên đăng nhập hết hạn. Đăng nhập lại để gửi đánh giá.',
              ),
            ),
          );
        await widget.onLogin();
        if (!mounted || widget.api.currentUserId == null) return;
        try {
          await widget.api.postReview(
            roomId: roomId(_room),
            text: text,
            rating: rating,
          );
          if (!mounted) return;
          setState(() => _reviews = widget.api.getReviews(roomId(_room)));
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Đã gửi đánh giá.')));
        } catch (retryError) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(retryError.toString())));
          }
        }
      } else if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  bool _isUserTokenError(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('token user') ||
        message.contains('hết hạn') ||
        message.contains('unauthorized') ||
        message.contains('401');
  }

  @override
  Widget build(BuildContext context) {
    final title = roomName(_room);
    final price = valueInt(_room['giaTien'] ?? _room['price']);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 285,
            leading: _roundAction(
              Icons.arrow_back,
              () => Navigator.pop(context),
            ),
            actions: [
              _roundAction(
                Icons.ios_share_outlined,
                () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Chia sẻ chỗ nghỉ')),
                ),
              ),
              _roundAction(
                _saved ? Icons.favorite : Icons.favorite_border,
                () {
                  widget.onSave();
                  setState(() => _saved = !_saved);
                },
                color: _saved ? AppColors.coral : AppColors.ink,
              ),
              const SizedBox(width: 12),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: StayImage(url: roomImage(_room)),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${valueInt(_room['khach'], 2)} khách · ${valueInt(_room['phongNgu'], 1)} phòng ngủ · ${valueInt(_room['giuong'], 1)} giường · ${valueInt(_room['phongTam'], 1)} phòng tắm',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 16),
                      const SizedBox(width: 5),
                      Text(
                        '${valueText(_room['saoDanhGia'], '4.9')} · ${valueText(_room['soDanhGia'], '12')} đánh giá',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 5),
                      const Icon(Icons.verified, size: 16),
                    ],
                  ),
                  const Divider(height: 30),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: const Text(
                      'Chủ nhà đón tiếp bạn',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text('Chủ nhà trên Airbnb'),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                  const Divider(height: 30),
                  _feature(
                    Icons.door_front_door_outlined,
                    'Tự nhận phòng',
                    'Tự nhận phòng bằng khóa thông minh',
                  ),
                  _feature(
                    Icons.location_on_outlined,
                    'Vị trí tuyệt vời',
                    placeName(_room),
                  ),
                  _feature(
                    Icons.calendar_month_outlined,
                    'Hủy miễn phí',
                    'Được hoàn tiền theo chính sách của chỗ nghỉ',
                  ),
                  const Divider(height: 30),
                  Text(
                    valueText(
                      _room['moTa'] ?? _room['description'],
                      'Không gian nghỉ ngơi thoải mái, được chuẩn bị chu đáo cho chuyến đi của bạn.',
                    ),
                    style: const TextStyle(fontSize: 15, height: 1.55),
                  ),
                  const Divider(height: 30),
                  const Text(
                    'Nơi này có những gì',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 18,
                    runSpacing: 18,
                    children: [
                      _amenity(Icons.wifi, 'Wi-Fi'),
                      _amenity(Icons.kitchen_outlined, 'Nhà bếp'),
                      _amenity(
                        Icons.local_laundry_service_outlined,
                        'Máy giặt',
                      ),
                      _amenity(Icons.ac_unit, 'Điều hòa'),
                      _amenity(Icons.local_parking_outlined, 'Chỗ đậu xe'),
                    ],
                  ),
                  const Divider(height: 34),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 17),
                      const SizedBox(width: 5),
                      const Text(
                        '4.9 · Đánh giá của khách',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _writeReview,
                        child: const Text('Viết đánh giá'),
                      ),
                    ],
                  ),
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: _reviews,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(12),
                          child: LinearProgressIndicator(
                            color: AppColors.coral,
                          ),
                        );
                      }
                      final reviews = snapshot.data ?? [];
                      if (reviews.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Text(
                            'Chưa có đánh giá. Hãy là người đầu tiên chia sẻ trải nghiệm.',
                            style: TextStyle(color: AppColors.muted),
                          ),
                        );
                      }
                      return Column(
                        children: reviews
                            .take(5)
                            .map((review) => _ReviewTile(review: review))
                            .toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(22, 13, 22, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(color: AppColors.ink, fontSize: 14),
                    children: [
                      TextSpan(
                        text: '$price USD',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                          fontSize: 16,
                        ),
                      ),
                      const TextSpan(text: ' / đêm'),
                    ],
                  ),
                ),
              ),
              FilledButton(
                onPressed: _reserve,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.coral,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 27,
                    vertical: 14,
                  ),
                ),
                child: const Text('Đặt phòng'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roundAction(
    IconData icon,
    VoidCallback onTap, {
    Color color = AppColors.ink,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
    child: CircleAvatar(
      backgroundColor: Colors.white.withValues(alpha: .92),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, size: 19, color: color),
      ),
    ),
  );

  Widget _feature(IconData icon, String title, String subtitle) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 11),
    child: Row(
      children: [
        Icon(icon, size: 23),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _amenity(IconData icon, String label) => SizedBox(
    width: 132,
    child: Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 9),
        Expanded(child: Text(label)),
      ],
    ),
  );
}

class _BookingSelection {
  const _BookingSelection(this.checkIn, this.checkOut, this.guests);
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
}

class _BookingSheet extends StatefulWidget {
  const _BookingSheet();
  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  DateTime? _start;
  DateTime? _end;
  int _guests = 1;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text(
              'Chuyến đi của bạn',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: _dateCard('Nhận phòng', _start)),
              const SizedBox(width: 10),
              Expanded(child: _dateCard('Trả phòng', _end)),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickDates,
            icon: const Icon(Icons.calendar_month_outlined),
            label: const Text('Chọn ngày'),
          ),
          const Divider(height: 28),
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Khách',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Người lớn và trẻ em',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              _counter(Icons.remove, () {
                if (_guests > 1) setState(() => _guests--);
              }),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Text('$_guests'),
              ),
              _counter(Icons.add, () => setState(() => _guests++)),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _start == null || _end == null
                  ? null
                  : () => Navigator.pop(
                      context,
                      _BookingSelection(_start!, _end!, _guests),
                    ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.coral,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
              child: const Text('Xác nhận đặt phòng'),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _dateCard(String label, DateTime? date) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.line),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          date == null ? 'Thêm ngày' : '${date.day}/${date.month}/${date.year}',
        ),
      ],
    ),
  );

  Widget _counter(IconData icon, VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFB0B0B0)),
      ),
      child: Icon(icon, size: 17),
    ),
  );

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      initialDateRange: _start != null && _end != null
          ? DateTimeRange(start: _start!, end: _end!)
          : null,
    );
    if (range != null) {
      setState(() {
        _start = range.start;
        _end = range.end;
      });
    }
  }
}

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog();
  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  final _controller = TextEditingController();
  int _rating = 5;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Đánh giá chỗ nghỉ'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            5,
            (index) => IconButton(
              onPressed: () => setState(() => _rating = index + 1),
              icon: Icon(
                Icons.star,
                color: index < _rating
                    ? const Color(0xFFFFB400)
                    : AppColors.line,
              ),
            ),
          ),
        ),
        TextField(
          controller: _controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Chia sẻ trải nghiệm của bạn',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Hủy'),
      ),
      FilledButton(
        onPressed: _controller.text.trim().isEmpty
            ? null
            : () => Navigator.pop(context, (_controller.text.trim(), _rating)),
        child: const Text('Gửi'),
      ),
    ],
  );
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});
  final Map<String, dynamic> review;

  @override
  Widget build(BuildContext context) {
    final user = review['nguoiBinhLuan'];
    final name = user is Map
        ? valueText(user['name'] ?? user['hoTen'], 'Khách Airbnb')
        : valueText(review['tenNguoiBinhLuan'], 'Khách Airbnb');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 21,
            backgroundImage: user is Map && user['avatar'] != null
                ? NetworkImage('${user['avatar']}')
                : null,
            child: user is Map && user['avatar'] != null
                ? null
                : const Icon(Icons.person),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  valueText(review['ngayBinhLuan'], ''),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 7),
                Text(
                  valueText(review['noiDung'] ?? review['comment']),
                  style: const TextStyle(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
