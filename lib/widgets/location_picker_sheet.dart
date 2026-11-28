import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/room_data.dart';

class LocationPickerSheet extends StatefulWidget {
  const LocationPickerSheet({
    super.key,
    required this.locations,
    required this.onSelected,
  });

  final List<Map<String, dynamic>> locations;
  final ValueChanged<Map<String, dynamic>> onSelected;

  @override
  State<LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<LocationPickerSheet> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final choices = widget.locations.where((location) {
      final value = valueText(
        location['tinhThanh'] ?? location['tenViTri'] ?? location['name'],
      );
      return value.toLowerCase().contains(_query.toLowerCase());
    }).toList();
    return SafeArea(
      child: Container(
        height: MediaQuery.sizeOf(context).height * .82,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Tìm điểm đến',
                filled: true,
                fillColor: const Color(0xFFF7F7F7),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(top: 22, bottom: 10),
                child: Text(
                  'Gợi ý điểm đến',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
            ),
            Expanded(
              child: choices.isEmpty
                  ? const Center(child: Text('Không tìm thấy địa điểm'))
                  : ListView.separated(
                      itemCount: choices.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final location = choices[index];
                        final name = valueText(
                          location['tinhThanh'] ??
                              location['tenViTri'] ??
                              location['name'],
                          'Địa điểm',
                        );
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F7F7),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(Icons.location_on_outlined),
                          ),
                          title: Text(name),
                          subtitle: Text(
                            valueText(
                              location['quocGia'] ?? location['country'],
                              'Việt Nam',
                            ),
                          ),
                          onTap: () => widget.onSelected(location),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 9, bottom: 18),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                    },
                    child: const Text('Xóa'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ink,
                    ),
                    child: const Text('Đóng'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
