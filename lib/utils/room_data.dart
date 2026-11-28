String valueText(dynamic value, [String fallback = '']) =>
    value == null || '$value'.trim().isEmpty ? fallback : '$value';

int valueInt(dynamic value, [int fallback = 0]) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? fallback;

String roomName(Map<String, dynamic> room) => valueText(
  room['tenPhong'] ?? room['name'] ?? room['title'],
  'Chỗ nghỉ tuyệt đẹp',
);

String roomImage(Map<String, dynamic> room) => valueText(
  room['hinhAnh'] ?? room['image'] ?? room['thumbnail'],
  'https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=1000',
);

int roomId(Map<String, dynamic> room) =>
    valueInt(room['id'] ?? room['maPhong']);

String placeName(Map<String, dynamic> room) {
  final position = room['viTri'];
  if (position is Map) {
    final place =
        position['tinhThanh'] ?? position['tenViTri'] ?? position['city'];
    if (place != null) return '$place';
  }
  return valueText(
    room['tinhThanh'] ?? room['tenViTri'] ?? room['location'],
    'Việt Nam',
  );
}
