# Airbnb Flutter
-	Học viên: Dương Quang Minh Mẫn 
-	Phone: 0908747886
-	Trung tâm Đào tạo CYBERSOFT
-	Dự án cuối khoá lớp Flutter 06 - AirBNB_quản lý đặt phòng, kết nối API Cybersoft.
## Chạy ứng dụng
Khóa API `CYBERSOFT_API_KEY` được khai báo trong `lib/utils/env.dart`.
## Các luồng chính
- Khám phá chỗ nghỉ và tìm theo địa điểm.
- Xem chi tiết, tiện nghi, đánh giá và thông tin đặt phòng.
- Lưu chỗ nghỉ yêu thích.
- Đăng nhập, đăng ký, đặt phòng và gửi đánh giá.
- Xem các chuyến đi đã đặt.
## API
Base URL: `https://airbnbnew.cybersoft.edu.vn/api`
API client sử dụng các nhóm route `vi-tri`, `phong-thue`, `auth`, `dat-phong` và `binh-luan`.

Dựa theo đặc tả Figma và swagger có sẵn của trung tâm:
https://www.figma.com/design/MdZONNLdDth98OQjKZcaVl/flutter-airbnb?m=auto&t=jhynh6ENzfDqHzn1-6
https://airbnbnew.cybersoft.edu.vn/swagger/index.html


## Cấu trúc folder VSCode
Mô tả:
utils — Tiện ích và cấu hình
•	[env.dart]: lưu CYBERSOFT_API_KEY  và địa chỉ API Airbnb để dùng trong ứng dụng.
•	[app_colors.dart]: tập trung các màu dùng chung như màu hồng Airbnb, màu chữ và màu đường viền.
•	[room_data.dart]: các hàm đọc dữ liệu phòng, ví dụ tên, ảnh, giá, mã phòng và địa điểm; hỗ trợ nhiều tên trường dữ liệu từ API.
services — Giao tiếp với API
•	[airbnb_api.dart]: gửi yêu cầu đến API Cybersoft, xử lý dữ liệu phản hồi và lỗi. File này cung cấp các chức năng lấy phòng, địa điểm, đánh giá, đăng nhập/đăng ký, đặt phòng và gửi nhận xét.
widgets — Thành phần giao diện dùng lại
•	[empty_state.dart]: giao diện thông báo khi chưa có dữ liệu hoặc cần đăng nhập.
•	[location_picker_sheet.dart]: bảng tìm kiếm và chọn địa điểm.
•	[rental_feed.dart]: hiển thị danh sách phòng, trạng thái đang tải, lỗi hoặc danh sách rỗng.
•	[room_card.dart]: thẻ phòng với ảnh, tên, địa điểm, giá, điểm đánh giá và nút yêu thích.
•	[stay_image.dart]: hiển thị ảnh chỗ nghỉ, kèm giao diện dự phòng khi ảnh lỗi hoặc đang tải.
pages — Các màn hình ứng dụng
•	[home_page.dart]: điều phối dữ liệu, điều hướng giữa các tab và mở trang chi tiết, đăng nhập, tìm địa điểm.
•	[explore_page.dart]: màn hình khám phá, thanh tìm kiếm, danh mục và danh sách chỗ nghỉ.
•	[saved_page.dart]: danh sách chỗ nghỉ đã lưu.
•	[trips_page.dart]: hiển thị các đặt phòng của người dùng.
•	[inbox_page.dart]: màn hình hộp thư.
•	[profile_page.dart]: thông tin tài khoản, đăng nhập và đăng xuất.
•	[room_detail_page.dart]: chi tiết chỗ nghỉ, chọn ngày và khách, đặt phòng, đọc và gửi đánh giá.
•	[auth_page.dart]: biểu mẫu đăng nhập và đăng ký.
