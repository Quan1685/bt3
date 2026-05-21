# HƯỚNG DẪN CÀI ĐẶT VÀ CHẠY DỰ ÁN QUẢN LÝ THƯ VIỆN
> Dự án Web App Quản Lý Thư Viện sử dụng Node.js (Express) phục vụ cả API Backend và Giao diện Frontend tĩnh. Dự án hỗ trợ kết nối đồng thời với cả **Microsoft SQL Server** và **MySQL** bằng cách cấu hình bật/tắt (comment/uncomment).

---

## 📌 PHẦN 1: Chuẩn Bị Công Cụ (Cho máy mới chưa cài gì)

Nếu bạn tải dự án về một máy tính hoàn toàn mới, hãy thực hiện cài đặt các công cụ sau theo thứ tự:

1. **Cài đặt Visual Studio Code (VSCode):**
   - Tải về và cài đặt tại: [https://code.visualstudio.com/](https://code.visualstudio.com/)
2. **Cài đặt Node.js:**
   - Tải phiên bản LTS (khuyên dùng bản 18 hoặc 20) tại: [https://nodejs.org/](https://nodejs.org/)
   - Sau khi cài xong, mở CMD/PowerShell trên máy tính gõ `node -v` và `npm -v` để kiểm tra xem đã nhận chưa.
3. **Cài đặt Cơ sở dữ liệu (Chọn 1 trong 2 loại):**
   * **Cách 1: Microsoft SQL Server** (Nếu máy đã có sẵn)
     - Cần cài đặt SQL Server Express và phần mềm quản lý SQL Server Management Studio (SSMS).
   * **Cách 2: MySQL** (Khuyên dùng khi mang sang máy khác nhẹ hơn)
     - Cách đơn giản nhất là cài đặt **XAMPP** (tải tại [https://www.apachefriends.org/](https://www.apachefriends.org/)) hoặc **Laragon** (tải tại [https://laragon.org/](https://laragon.org/)). Sau khi cài xong, khởi động dịch vụ **Apache** và **MySQL**.

---

## 📌 PHẦN 2: Thiết Lập Cơ Sở Dữ Liệu (Database)

Bạn hãy chọn **CÁCH A** hoặc **CÁCH B** tùy thuộc vào cơ sở dữ liệu trên máy hiện tại của bạn.

### CÁCH A: Sử dụng Microsoft SQL Server (Mặc định)
1. Mở phần mềm **SSMS (SQL Server Management Studio)** và đăng nhập vào server của bạn.
2. Mở file [tao_base.sql](file:///c:/Users/ADMIN/Documents/bt3/tao_base.sql) trong dự án, copy toàn bộ nội dung hoặc mở trực tiếp bằng SSMS và nhấn **Execute (F5)** để tạo cấu trúc cơ sở dữ liệu, các bảng, index, trigger và thủ tục lưu trữ.
3. Mở file [QuanLyThuVien_fixed_v3.sql](file:///c:/Users/ADMIN/Documents/bt3/QuanLyThuVien_fixed_v3.sql) trong dự án và nhấn **Execute (F5)** để nạp toàn bộ dữ liệu mẫu (thành viên, sách, nhân viên, phiếu mượn...).

---

### CÁCH B: Sử dụng MySQL (Cho máy khác không có SQL Server)
1. Mở phần mềm quản lý MySQL (ví dụ: **phpMyAdmin** bằng cách vào trình duyệt gõ `http://localhost/phpmyadmin` hoặc sử dụng **DBeaver** / **MySQL Workbench**).
2. Tạo mới một cơ sở dữ liệu có tên là `QuanLyThuVien` với Collation là `utf8mb4_general_ci` hoặc `utf8mb4_unicode_ci`.
3. Nhấp vào mục **Import** (Nhập) trong công cụ quản lý, chọn file [quanlythuvien_mysql.sql](file:///c:/Users/ADMIN/Documents/bt3/quanlythuvien_mysql.sql) ở thư mục gốc của dự án này và chạy để tự động tạo toàn bộ cấu trúc bảng, trigger và dữ liệu mẫu đầy đủ cho MySQL.

---

## 📌 PHẦN 3: Cấu Hình Mã Nguồn Kết Nối Database

Dự án đã được tích hợp một bộ chuyển đổi câu lệnh SQL thông minh (T-SQL sang MySQL adapter) giúp bạn chạy trơn tru ứng dụng trên MySQL mà không cần thay đổi bất cứ dòng code xử lý API nào.

### Bước 1: Cấu hình file biến môi trường `.env`
Mở file [QuanLyThuVien_WebApp/.env](file:///c:/Users/ADMIN/Documents/bt3/QuanLyThuVien_WebApp/.env) trên VSCode:
* **Nếu chạy SQL Server (Mặc định):** Giữ nguyên cấu hình ban đầu.
* **Nếu chạy MySQL:** Hãy thêm dấu `#` vào trước các dòng cấu hình SQL Server và bỏ dấu `#` trước cấu hình MySQL:
  ```env
  # --- CẤU HÌNH 1: KẾT NỐI MICROSOFT SQL SERVER ---
  # DB_SERVER=DESKTOP-1FI4ANO\B
  # DB_USER=sa
  # DB_PASSWORD=02042004
  # DB_NAME=QuanLyThuVien
  # PORT=3000

  # --- CẤU HÌNH 2: KẾT NỐI MYSQL ---
  DB_SERVER=localhost
  DB_USER=root
  DB_PASSWORD=mật_khẩu_mysql_của_bạn
  DB_NAME=QuanLyThuVien
  PORT=3000
  ```

---

### Bước 2: Cấu hình kết nối trong file `db.js`
Mở file [QuanLyThuVien_WebApp/db.js](file:///c:/Users/ADMIN/Documents/bt3/QuanLyThuVien_WebApp/db.js) trên VSCode:
* **Nếu chạy SQL Server (Mặc định):** Giữ nguyên file.
* **Nếu chạy MySQL:**
  1. Thêm ký hiệu bình luận khối `/*` ở trước và `*/` ở sau phần **CÁCH 1** (SQL Server).
  2. Xóa ký hiệu bình luận khối `/*` ở trước và `*/` ở cuối phần **CÁCH 2** (MySQL) để kích hoạt kết nối MySQL và bộ chuyển đổi adapter.

---

## 📌 PHẦN 4: Khởi Chạy Ứng Dụng Trên VSCode trống

Thực hiện các bước dưới đây trên VSCode:

1. **Mở thư mục dự án:**
   - Mở VSCode, chọn **File** -> **Open Folder...** -> Chọn thư mục `bt3` vừa clone về.
2. **Mở Terminal:**
   - Vào menu trên cùng: **Terminal** -> **New Terminal** (hoặc nhấn tổ hợp phím ``Ctrl + ` ``).
3. **Di chuyển vào thư mục chứa code Web App:**
   - Trong Terminal, gõ lệnh sau rồi nhấn Enter:
     ```bash
     cd QuanLyThuVien_WebApp
     ```
4. **Cài đặt các thư viện (node_modules):**
   - Gõ lệnh sau để tải các package cần thiết về máy mới:
     ```bash
     npm install
     ```
5. **Khởi chạy Server:**
   - Gõ lệnh để chạy dự án:
     ```bash
     npm start
     ```
   - Khi màn hình xuất hiện thông báo:
     `Connected to MySQL successfully!` (hoặc `Connected to SQL Server successfully!`) và `Server is running at http://localhost:3000` nghĩa là dự án đã chạy thành công!
6. **Mở Giao Diện Web:**
   - Mở trình duyệt web bất kỳ (Chrome, Edge, Firefox) và truy cập đường link sau:
     [http://localhost:3000](http://localhost:3000)

---

## 🔐 THÔNG TIN ĐĂNG NHẬP MẶC ĐỊNH (Dữ liệu mẫu)

Hệ thống đã chuẩn bị sẵn một số tài khoản nhân viên để bạn test các chức năng quản lý sách, thành viên, mượn trả:

| Vai trò | Tài khoản | Mật khẩu | Chức vụ |
|---|---|---|---|
| **Quản lý** | `hoa.tran` | `hash_123456` | Toàn quyền kiểm soát |
| **Thủ thư** | `binh.nv` | `hash_123456` | Quản lý sách & phiếu mượn |
| **Thủ thư** | `mai.lt` | `hash_123456` | Quản lý sách & phiếu mượn |
