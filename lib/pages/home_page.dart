import 'package:flutter/material.dart';

import '../services/airbnb_api.dart';
import '../utils/app_colors.dart';
import '../utils/room_data.dart';
import '../widgets/location_picker_sheet.dart';
import 'auth_page.dart';
import 'explore_page.dart';
import 'inbox_page.dart';
import 'profile_page.dart';
import 'room_detail_page.dart';
import 'saved_page.dart';
import 'trips_page.dart';

class AirbnbHome extends StatefulWidget {
  const AirbnbHome({super.key});

  @override
  State<AirbnbHome> createState() => _AirbnbHomeState();
}

class _AirbnbHomeState extends State<AirbnbHome> {
  final AirbnbApi _api = AirbnbApi();
  List<Map<String, dynamic>> _rooms = [];
  List<Map<String, dynamic>> _locations = [];
  final Set<int> _savedIds = {};
  int _tab = 0;
  bool _loading = true;
  String? _error;
  String? _selectedPlace;
  String? _userName;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([_api.getRooms(), _api.getLocations()]);
      if (!mounted) return;
      setState(() {
        _rooms = results[0];
        _locations = results[1];
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _selectLocation(Map<String, dynamic> location) async {
    final id = valueInt(location['id'] ?? location['maViTri']);
    setState(() {
      _selectedPlace = valueText(
        location['tinhThanh'] ?? location['tenViTri'] ?? location['name'],
        'Địa điểm',
      );
      _loading = true;
      _error = null;
    });
    Navigator.pop(context);
    try {
      final rooms = await _api.getRoomsByLocation(id);
      if (!mounted) return;
      setState(() {
        _rooms = rooms;
        _loading = false;
        _tab = 0;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _openSearch() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LocationPickerSheet(
        locations: _locations,
        onSelected: _selectLocation,
      ),
    );
  }

  Future<void> _openAccount() async {
    final result = await Navigator.push<AuthResult>(
      context,
      MaterialPageRoute(builder: (_) => AuthPage(api: _api)),
    );
    if (result == null || !mounted) return;
    setState(() => _userName = result.name);
  }

  void _logOut() {
    setState(() {
      _userName = null;
      _api.currentUserId = null;
    });
  }

  void _toggleSaved(Map<String, dynamic> room) {
    setState(() {
      final id = roomId(room);
      if (_savedIds.contains(id)) {
        _savedIds.remove(id);
      } else {
        _savedIds.add(id);
      }
    });
  }

  void _openRoom(Map<String, dynamic> room) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => RoomDetailPage(
          api: _api,
          room: room,
          isSaved: _savedIds.contains(roomId(room)),
          onSave: () => _toggleSaved(room),
          isLoggedIn: _userName != null,
          onLogin: _openAccount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      ExplorePage(
        rooms: _rooms,
        loading: _loading,
        error: _error,
        selectedPlace: _selectedPlace,
        onSearch: _openSearch,
        onRefresh: _load,
        isSaved: (room) => _savedIds.contains(roomId(room)),
        onSave: _toggleSaved,
        onOpenRoom: _openRoom,
      ),
      SavedPage(
        rooms: _rooms
            .where((room) => _savedIds.contains(roomId(room)))
            .toList(),
        loading: _loading,
        error: _error,
        onRefresh: _load,
        onSave: _toggleSaved,
        onOpenRoom: _openRoom,
      ),
      TripsPage(
        api: _api,
        isLoggedIn: _userName != null,
        onLogin: _openAccount,
      ),
      const InboxPage(),
      ProfilePage(
        userName: _userName,
        onLogin: _openAccount,
        onLogOut: _logOut,
      ),
    ];
    return Scaffold(
      body: SafeArea(child: pages[_tab]),
      bottomNavigationBar: NavigationBar(
        height: 68,
        selectedIndex: _tab,
        backgroundColor: Colors.white,
        indicatorColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: [
          _destination(Icons.search_rounded, 'Khám phá', 0),
          _destination(Icons.favorite_border, 'Yêu thích', 1),
          _destination(Icons.travel_explore_outlined, 'Chuyến đi', 2),
          _destination(Icons.chat_bubble_outline, 'Hộp thư', 3),
          _destination(Icons.person_outline, 'Hồ sơ', 4),
        ],
      ),
    );
  }

  NavigationDestination _destination(IconData icon, String label, int index) =>
      NavigationDestination(
        icon: Icon(
          icon,
          color: _tab == index ? AppColors.coral : const Color(0xFF8C8C8C),
        ),
        label: label,
      );
}
