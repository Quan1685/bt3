-- ============================================================
--  DỮ LIỆU MẪU ĐẦY ĐỦ - HỆ THỐNG QUẢN LÝ THƯ VIỆN
-- ============================================================

USE QuanLyThuVien;
GO

-- ============================================================
-- 1. THỂ LOẠI SÁCH (10 thể loại)
-- ============================================================
DELETE FROM PHAT;
DELETE FROM MUON_SACH;
DELETE FROM SACH;
DELETE FROM THANH_VIEN;
DELETE FROM NHAN_VIEN;
DELETE FROM THE_LOAI;

DBCC CHECKIDENT ('THE_LOAI',   RESEED, 0);
DBCC CHECKIDENT ('SACH',       RESEED, 0);
DBCC CHECKIDENT ('NHAN_VIEN',  RESEED, 0);
DBCC CHECKIDENT ('THANH_VIEN', RESEED, 0);
DBCC CHECKIDENT ('MUON_SACH',  RESEED, 0);
DBCC CHECKIDENT ('PHAT',       RESEED, 0);
GO

INSERT INTO THE_LOAI (TenTheLoai, MoTa) VALUES
(N'Văn học Việt Nam',       N'Tiểu thuyết, truyện ngắn, thơ ca của các tác giả Việt Nam'),
(N'Văn học nước ngoài',     N'Tác phẩm văn học dịch từ các ngôn ngữ nước ngoài'),
(N'Kỹ thuật - Công nghệ',   N'Lập trình, điện tử, cơ khí, trí tuệ nhân tạo'),
(N'Kinh tế - Quản trị',     N'Quản trị kinh doanh, tài chính, marketing, khởi nghiệp'),
(N'Khoa học tự nhiên',      N'Vật lý, hóa học, sinh học, toán học'),
(N'Lịch sử - Địa lý',       N'Lịch sử Việt Nam, lịch sử thế giới, địa lý'),
(N'Tâm lý - Kỹ năng sống',  N'Phát triển bản thân, kỹ năng mềm, tâm lý học'),
(N'Thiếu nhi',              N'Sách dành cho trẻ em và thiếu niên'),
(N'Triết học - Tôn giáo',   N'Triết học Đông Tây, tôn giáo, tư tưởng'),
(N'Y học - Sức khỏe',       N'Y học thường thức, dinh dưỡng, sức khỏe');
GO

-- ============================================================
-- 2. SÁCH (50 cuốn)
-- ============================================================
INSERT INTO SACH (TenSach, TacGia, NhaXuatBan, NamXuatBan, MaTheLoai, SoLuong, SoLuongConLai, GiaTri) VALUES
-- Văn học Việt Nam (MaTheLoai = 1)
(N'Dế Mèn Phiêu Lưu Ký',           N'Tô Hoài',             N'NXB Kim Đồng',        1941, 1, 5, 5, 65000),
(N'Số Đỏ',                          N'Vũ Trọng Phụng',      N'NXB Văn Học',         1936, 1, 4, 4, 75000),
(N'Tắt Đèn',                        N'Ngô Tất Tố',          N'NXB Văn Học',         1939, 1, 3, 3, 68000),
(N'Chí Phèo',                       N'Nam Cao',             N'NXB Văn Học',         1941, 1, 6, 6, 55000),
(N'Truyện Kiều',                    N'Nguyễn Du',           N'NXB Giáo Dục',        2020, 1, 8, 8, 72000),
(N'Nỗi Buồn Chiến Tranh',           N'Bảo Ninh',            N'NXB Hội Nhà Văn',     1990, 1, 4, 4, 89000),
(N'Mắt Biếc',                       N'Nguyễn Nhật Ánh',     N'NXB Trẻ',             1990, 1, 7, 7, 95000),
(N'Cho Tôi Xin Một Vé Đi Tuổi Thơ', N'Nguyễn Nhật Ánh',   N'NXB Trẻ',             2008, 1, 6, 6, 88000),
(N'Đất Rừng Phương Nam',            N'Đoàn Giỏi',           N'NXB Kim Đồng',        1957, 1, 5, 5, 79000),
(N'Lão Hạc',                        N'Nam Cao',             N'NXB Văn Học',         1943, 1, 4, 4, 52000),

-- Văn học nước ngoài (MaTheLoai = 2)
(N'Nhà Giả Kim',                    N'Paulo Coelho',        N'NXB Hội Nhà Văn',     1988, 2, 8, 8, 105000),
(N'Đắc Nhân Tâm',                   N'Dale Carnegie',       N'NXB Tổng Hợp TP.HCM', 1936, 2, 10, 10, 88000),
(N'Chiến Tranh Và Hòa Bình',        N'Leo Tolstoy',         N'NXB Văn Học',         2019, 2, 3, 3, 215000),
(N'Tội Ác Và Hình Phạt',            N'Fyodor Dostoevsky',   N'NXB Văn Học',         2018, 2, 4, 4, 185000),
(N'Những Người Khốn Khổ',           N'Victor Hugo',         N'NXB Văn Học',         2017, 2, 5, 5, 195000),
(N'Bố Già',                         N'Mario Puzo',          N'NXB Hội Nhà Văn',     1969, 2, 6, 6, 145000),
(N'Harry Potter Và Hòn Đá Phù Thủy',N'J.K. Rowling',        N'NXB Trẻ',             1997, 2, 9, 9, 125000),
(N'Giết Con Chim Nhại',             N'Harper Lee',          N'NXB Văn Học',         1960, 2, 4, 4, 115000),

-- Kỹ thuật - Công nghệ (MaTheLoai = 3)
(N'Clean Code',                     N'Robert C. Martin',    N'Prentice Hall',       2008, 3, 5, 5, 380000),
(N'Lập Trình Python Từ Cơ Bản',     N'Nguyễn Văn Hưng',    N'NXB Thông Tin',       2022, 3, 6, 6, 135000),
(N'JavaScript: The Good Parts',     N'Douglas Crockford',   N'O''Reilly Media',     2008, 3, 4, 4, 295000),
(N'Thiết Kế Hướng Đối Tượng',       N'Trần Minh Tuấn',      N'NXB KHKT',            2020, 3, 5, 5, 178000),
(N'Trí Tuệ Nhân Tạo - Nhập Môn',   N'Stuart Russell',      N'NXB ĐHQG',            2021, 3, 4, 4, 320000),
(N'Docker Deep Dive',               N'Nigel Poulton',       N'NXB Lao Động',        2020, 3, 3, 3, 245000),

-- Kinh tế - Quản trị (MaTheLoai = 4)
(N'Tư Duy Nhanh Và Chậm',           N'Daniel Kahneman',     N'NXB Thế Giới',        2011, 4, 7, 7, 135000),
(N'Khởi Nghiệp Tinh Gọn',           N'Eric Ries',           N'NXB Lao Động XH',     2011, 4, 6, 6, 118000),
(N'Từ Tốt Đến Vĩ Đại',              N'Jim Collins',         N'NXB Trẻ',             2001, 4, 5, 5, 145000),
(N'Cha Giàu Cha Nghèo',             N'Robert Kiyosaki',     N'NXB Trẻ',             1997, 4, 12, 12, 98000),
(N'Marketing Căn Bản',              N'Philip Kotler',       N'NXB Lao Động',        2017, 4, 8, 8, 225000),
(N'Nghệ Thuật Bán Hàng Bậc Cao',    N'Zig Ziglar',          N'NXB Tổng Hợp',        2015, 4, 5, 5, 112000),

-- Khoa học tự nhiên (MaTheLoai = 5)
(N'Vật Lý Vui',                     N'Yakov Perelman',      N'NXB Giáo Dục',        2013, 5, 6, 6, 85000),
(N'Lược Sử Thời Gian',              N'Stephen Hawking',     N'NXB Trẻ',             1988, 5, 7, 7, 105000),
(N'Genome - Câu Chuyện Của 23 Đôi', N'Matt Ridley',         N'NXB Trẻ',             1999, 5, 4, 4, 128000),
(N'Toán Học Vui Vẻ',                N'Lê Nguyên Long',      N'NXB Giáo Dục',        2019, 5, 8, 8, 68000),

-- Lịch sử - Địa lý (MaTheLoai = 6)
(N'Lịch Sử Việt Nam Bằng Tranh',    N'Trần Bạch Đằng',      N'NXB Trẻ',             2000, 6, 10, 10, 125000),
(N'Sapiens - Lược Sử Loài Người',   N'Yuval Noah Harari',   N'NXB Tri Thức',        2011, 6, 9, 9, 179000),
(N'Đế Quốc Mông Cổ',               N'Jack Weatherford',    N'NXB Hội Nhà Văn',     2004, 6, 4, 4, 145000),

-- Tâm lý - Kỹ năng sống (MaTheLoai = 7)
(N'7 Thói Quen Hiệu Quả',           N'Stephen Covey',       N'NXB Tổng Hợp',        1989, 7, 10, 10, 115000),
(N'Sức Mạnh Của Hiện Tại',          N'Eckhart Tolle',       N'NXB Hội Nhà Văn',     1997, 7, 6, 6, 108000),
(N'Người Bán Hàng Giỏi Nhất TG',   N'Og Mandino',          N'NXB Tổng Hợp',        1968, 7, 7, 7, 95000),
(N'Mindset - Tâm Lý Học Thành Công',N'Carol S. Dweck',      N'NXB Lao Động XH',     2006, 7, 8, 8, 118000),
(N'Đừng Bao Giờ Đi Ăn Một Mình',   N'Keith Ferrazzi',      N'NXB Trẻ',             2005, 7, 5, 5, 102000),

-- Thiếu nhi (MaTheLoai = 8)
(N'Doraemon - Tập 1',               N'Fujiko F. Fujio',     N'NXB Kim Đồng',        1969, 8, 15, 15, 25000),
(N'Thám Tử Lừng Danh Conan - T1',  N'Gosho Aoyama',        N'NXB Kim Đồng',        1994, 8, 12, 12, 28000),
(N'Hoàng Tử Bé',                    N'Antoine de St-Exupéry',N'NXB Hội Nhà Văn',   1943, 8, 8, 8, 75000),

-- Y học - Sức khỏe (MaTheLoai = 10)
(N'Sức Khỏe Trong Tầm Tay',        N'Bác Sĩ Nguyễn Lân Đính',N'NXB Y Học',        2018, 10, 6, 6, 95000),
(N'Dinh Dưỡng Cho Não Bộ',         N'Lisa Mosconi',        N'NXB Lao Động',        2020, 10, 5, 5, 135000),
(N'Suối Nguồn',                    N'Ayn Rand',            N'NXB Văn Học',         2016, 9, 4, 4, 165000),
(N'Thế Giới Của Sophie',           N'Jostein Gaarder',     N'NXB Hội Nhà Văn',     2019, 9, 6, 6, 155000),
(N'Muôn Kiếp Nhân Sinh',           N'Nguyên Phong',        N'NXB Tổng Hợp',        2020, 9, 7, 7, 128000);
GO

-- ============================================================
-- 3. NHÂN VIÊN (5 người)
-- ============================================================
INSERT INTO NHAN_VIEN (HoTen, ChucVu, TaiKhoan, MatKhau) VALUES
(N'Trần Thị Hoa',       N'Quản lý',      'hoa.tran',     'hash_123456'),
(N'Nguyễn Văn Bình',    N'Thủ thư',      'binh.nv',      'hash_123456'),
(N'Lê Thị Mai',         N'Thủ thư',      'mai.lt',       'hash_123456'),
(N'Phạm Quốc Hùng',    N'Thủ thư',      'hung.pq',      'hash_123456'),
(N'Vũ Thị Lan',         N'Thủ kho',      'lan.vt',       'hash_123456');
GO

-- ============================================================
-- 4. THÀNH VIÊN (30 người)
-- ============================================================
INSERT INTO THANH_VIEN (HoTen, Email, SoDienThoai, DiaChi, NgayDangKy, NgayHetHan, TrangThai) VALUES
(N'Nguyễn Minh Tuấn',   'tuan.nm@gmail.com',    '0901234567', N'12 Lý Thường Kiệt, Hoàn Kiếm, Hà Nội',     '2024-01-10', '2026-12-31', N'Hoạt động'),
(N'Trần Thị Thu Hà',    'ha.ttt@gmail.com',     '0912345678', N'45 Nguyễn Huệ, Q1, TP.HCM',                '2024-02-15', '2026-06-30', N'Hoạt động'),
(N'Lê Văn Đức',         'duc.lv@yahoo.com',     '0923456789', N'78 Trần Phú, Hải Châu, Đà Nẵng',           '2024-01-20', '2026-09-15', N'Hoạt động'),
(N'Phạm Thu Hằng',      'hang.pt@gmail.com',    '0934567890', N'23 Điện Biên Phủ, Bình Thạnh, TP.HCM',     '2024-03-05', '2026-03-04', N'Hoạt động'),
(N'Hoàng Đức Anh',      'anh.hd@gmail.com',     '0945678901', N'56 Láng Hạ, Đống Đa, Hà Nội',              '2024-01-08', '2027-01-07', N'Hoạt động'),
(N'Vũ Thị Ngọc',        'ngoc.vt@gmail.com',    '0956789012', N'89 Bạch Đằng, Hai Bà Trưng, Hà Nội',       '2024-04-12', '2026-04-11', N'Hoạt động'),
(N'Đặng Văn Long',      'long.dv@gmail.com',    '0967890123', N'34 Nguyễn Thị Minh Khai, Q3, TP.HCM',      '2024-02-28', '2025-12-31', N'Hoạt động'),
(N'Bùi Thị Lan',        'lan.bt@gmail.com',     '0978901234', N'67 Phan Đình Phùng, Ba Đình, Hà Nội',      '2024-05-20', '2026-05-19', N'Hoạt động'),
(N'Ngô Quang Minh',     'minh.nq@gmail.com',    '0989012345', N'12 Lê Duẩn, Hải Châu, Đà Nẵng',            '2024-03-15', '2026-03-14', N'Hoạt động'),
(N'Đinh Thị Phương',    'phuong.dt@gmail.com',  '0990123456', N'45 Hoàng Hoa Thám, Tây Hồ, Hà Nội',        '2024-06-01', '2026-05-31', N'Hoạt động'),
(N'Trương Văn Khoa',    'khoa.tv@gmail.com',    '0901111222', N'78 Cách Mạng Tháng 8, Q10, TP.HCM',         '2024-01-25', '2025-06-30', N'Hoạt động'),
(N'Lý Thị Thúy',        'thuy.lt@gmail.com',    '0912222333', N'23 Nguyễn Trãi, Thanh Xuân, Hà Nội',       '2024-07-10', '2026-07-09', N'Hoạt động'),
(N'Phan Hữu Nghĩa',     'nghia.ph@gmail.com',   '0923333444', N'56 Trương Định, Hai Bà Trưng, Hà Nội',     '2024-02-10', '2024-12-31', N'Hết hạn'),
(N'Cao Thị Mỹ Linh',    'linh.ctm@gmail.com',   '0934444555', N'89 Đinh Tiên Hoàng, Q1, TP.HCM',           '2024-08-05', '2026-08-04', N'Hoạt động'),
(N'Dương Văn Tùng',     'tung.dv@gmail.com',    '0945555666', N'34 Kim Mã, Ba Đình, Hà Nội',                '2024-01-30', '2025-01-29', N'Tạm khóa'),
(N'Hồ Thị Bích Ngọc',   'ngoc.htb@gmail.com',   '0956666777', N'67 Lê Lợi, Hải Châu, Đà Nẵng',             '2024-09-12', '2026-09-11', N'Hoạt động'),
(N'Mai Xuân Hùng',      'hung.mx@gmail.com',    '0967777888', N'12 Bà Triệu, Hoàn Kiếm, Hà Nội',           '2024-04-18', '2026-04-17', N'Hoạt động'),
(N'Lưu Thị Hương',      'huong.lt@gmail.com',   '0978888999', N'45 Phạm Ngọc Thạch, Q3, TP.HCM',           '2024-10-01', '2026-09-30', N'Hoạt động'),
(N'Tạ Quang Trung',     'trung.tq@gmail.com',   '0989999000', N'78 Giảng Võ, Ba Đình, Hà Nội',              '2024-03-22', '2026-03-21', N'Hoạt động'),
(N'Nguyễn Thị Hồng',    'hong.ntt@gmail.com',   '0900000111', N'23 Phan Chu Trinh, Hoàn Kiếm, Hà Nội',     '2024-11-15', '2026-11-14', N'Hoạt động'),
(N'Trần Đức Việt',      'viet.td@gmail.com',    '0911111222', N'56 Nguyễn Văn Cừ, Q5, TP.HCM',             '2024-05-30', '2026-05-29', N'Hoạt động'),
(N'Vương Thị Thu',      'thu.vt@gmail.com',     '0922222333', N'89 Chùa Bộc, Đống Đa, Hà Nội',             '2024-12-01', '2026-11-30', N'Hoạt động'),
(N'Đinh Văn Sơn',       'son.dv@gmail.com',     '0933333444', N'34 Điện Biên Phủ, Chính Gián, Đà Nẵng',    '2024-06-15', '2026-06-14', N'Hoạt động'),
(N'Bạch Thị Tuyết',     'tuyet.bt@gmail.com',   '0944444555', N'67 Lý Nam Đế, Hoàn Kiếm, Hà Nội',          '2025-01-10', '2027-01-09', N'Hoạt động'),
(N'Phùng Văn Đạt',      'dat.pv@gmail.com',     '0955555666', N'12 Võ Thị Sáu, Q3, TP.HCM',                '2025-02-05', '2027-02-04', N'Hoạt động'),
(N'Nghiêm Thị Nga',     'nga.nt@gmail.com',     '0966666777', N'45 Tôn Đức Thắng, Đống Đa, Hà Nội',        '2025-01-20', '2027-01-19', N'Hoạt động'),
(N'Lê Quang Vinh',      'vinh.lq@gmail.com',    '0977777888', N'78 Đường Thành, Hoàn Kiếm, Hà Nội',        '2025-03-01', '2027-02-28', N'Hoạt động'),
(N'Đoàn Thị Cẩm Ly',   'ly.dtc@gmail.com',     '0988888999', N'23 Lê Văn Lương, Cầu Giấy, Hà Nội',        '2025-02-14', '2027-02-13', N'Hoạt động'),
(N'Khổng Văn Thắng',    'thang.kv@gmail.com',   '0999999000', N'56 Đội Cấn, Ba Đình, Hà Nội',               '2025-03-15', '2027-03-14', N'Hoạt động'),
(N'Chu Thị Diệu Linh',  'linh.ctd@gmail.com',   '0900001111', N'89 Nguyễn Chí Thanh, Đống Đa, Hà Nội',     '2025-04-01', '2027-03-31', N'Hoạt động');
GO

-- ============================================================
-- 5. PHIẾU MƯỢN SÁCH (40 phiếu - đa dạng trạng thái)
-- ============================================================

-- Đã trả (lịch sử)
INSERT INTO MUON_SACH (MaTV, MaSach, MaNV_Duyet, NgayMuon, NgayHenTra, NgayTraThuc, TrangThai) VALUES
(1,  11, 2, '2025-10-01', '2025-10-15', '2025-10-13', N'Đã trả'),
(2,  12, 2, '2025-10-03', '2025-10-17', '2025-10-16', N'Đã trả'),
(3,  19, 3, '2025-10-05', '2025-10-19', '2025-10-20', N'Đã trả'),  -- trễ 1 ngày
(4,  28, 2, '2025-10-10', '2025-10-24', '2025-10-24', N'Đã trả'),
(5,  37, 3, '2025-10-12', '2025-10-26', '2025-10-25', N'Đã trả'),
(6,   1, 2, '2025-10-15', '2025-10-29', '2025-10-28', N'Đã trả'),
(7,  36, 4, '2025-10-18', '2025-11-01', '2025-11-05', N'Đã trả'),  -- trễ 4 ngày
(8,  17, 2, '2025-10-20', '2025-11-03', '2025-11-03', N'Đã trả'),
(9,  25, 3, '2025-10-22', '2025-11-05', '2025-11-04', N'Đã trả'),
(10, 42, 2, '2025-10-25', '2025-11-08', '2025-11-10', N'Đã trả'),  -- trễ 2 ngày
(11,  7, 3, '2025-11-01', '2025-11-15', '2025-11-14', N'Đã trả'),
(12, 32, 4, '2025-11-05', '2025-11-19', '2025-11-19', N'Đã trả'),
(13, 13, 2, '2025-11-08', '2025-11-22', '2025-11-21', N'Đã trả'),
(14, 20, 3, '2025-11-10', '2025-11-24', '2025-11-30', N'Đã trả'),  -- trễ 6 ngày
(15, 44, 2, '2025-11-12', '2025-11-26', '2025-11-26', N'Đã trả'),
(1,  38, 2, '2025-11-15', '2025-11-29', '2025-11-28', N'Đã trả'),
(2,  29, 3, '2025-11-18', '2025-12-02', '2025-12-01', N'Đã trả'),
(3,   4, 4, '2025-11-20', '2025-12-04', '2025-12-06', N'Đã trả'),  -- trễ 2 ngày
(16,  8, 2, '2025-12-01', '2025-12-15', '2025-12-14', N'Đã trả'),
(17, 22, 3, '2025-12-03', '2025-12-17', '2025-12-17', N'Đã trả'),
(18, 33, 2, '2025-12-05', '2025-12-19', '2025-12-18', N'Đã trả'),
(19,  5, 4, '2025-12-08', '2025-12-22', '2025-12-22', N'Đã trả'),
(20, 47, 2, '2025-12-10', '2025-12-24', '2025-12-23', N'Đã trả'),

-- Đang mượn (hiện tại)
(21, 11, 2, '2026-04-01', '2026-04-22', NULL, N'Đang mượn'),
(22, 19, 3, '2026-04-05', '2026-04-26', NULL, N'Đang mượn'),
(23, 36, 2, '2026-04-08', '2026-04-29', NULL, N'Đang mượn'),
(24, 28, 4, '2026-04-10', '2026-05-01', NULL, N'Đang mượn'),
(25, 12, 2, '2026-04-12', '2026-05-03', NULL, N'Đang mượn'),
(26, 43, 3, '2026-04-15', '2026-05-06', NULL, N'Đang mượn'),
(27,  7, 2, '2026-04-16', '2026-05-07', NULL, N'Đang mượn'),
(28, 25, 4, '2026-04-18', '2026-05-09', NULL, N'Đang mượn'),
(29, 17, 2, '2026-04-20', '2026-05-11', NULL, N'Đang mượn'),
(30, 45, 3, '2026-04-21', '2026-05-12', NULL, N'Đang mượn'),

-- Quá hạn (chưa trả)
(1,   2, 2, '2026-03-15', '2026-03-29', NULL, N'Đang mượn'),
(4,  14, 3, '2026-03-18', '2026-04-01', NULL, N'Đang mượn'),
(6,  23, 2, '2026-03-20', '2026-04-03', NULL, N'Đang mượn'),
(9,  39, 4, '2026-03-22', '2026-04-05', NULL, N'Đang mượn'),
(11, 31, 2, '2026-03-25', '2026-04-08', NULL, N'Đang mượn'),
(14, 48, 3, '2026-03-28', '2026-04-11', NULL, N'Đang mượn'),
(16, 16, 2, '2026-04-01', '2026-04-15', NULL, N'Đang mượn')
GO

-- Cập nhật trạng thái thực tế cho phiếu quá hạn
UPDATE MUON_SACH
SET TrangThai = N'Quá hạn'
WHERE NgayHenTra < CAST(GETDATE() AS DATE)
  AND TrangThai = N'Đang mượn'
  AND NgayTraThuc IS NULL;

-- Cập nhật số lượng còn lại theo phiếu đang mượn + quá hạn
UPDATE SACH SET SoLuongConLai = SoLuong -
    (SELECT COUNT(*) FROM MUON_SACH
     WHERE MaSach = SACH.MaSach
       AND TrangThai IN (N'Đang mượn', N'Quá hạn'))
WHERE SoLuong > 0;
GO

-- ============================================================
-- 6. PHIẾU PHẠT (cho các lần trả trễ)
-- ============================================================
INSERT INTO PHAT (MaMuon, SoTienPhat, LyDo, TrangThaiThanhToan, NgayThanhToan) VALUES
(3,  5000,  N'Trả sách trễ 1 ngày',  N'Đã thanh toán', '2025-10-20'),
(7,  20000, N'Trả sách trễ 4 ngày',  N'Đã thanh toán', '2025-11-05'),
(10, 10000, N'Trả sách trễ 2 ngày',  N'Đã thanh toán', '2025-11-10'),
(14, 30000, N'Trả sách trễ 6 ngày',  N'Đã thanh toán', '2025-11-30'),
(18, 10000, N'Trả sách trễ 2 ngày',  N'Đã thanh toán', '2025-12-06'),
-- Phạt quá hạn chưa thu
(34, 120000, N'Quá hạn ' + CAST(DATEDIFF(DAY,'2026-03-29', CAST(GETDATE() AS DATE)) AS NVARCHAR) + N' ngày', N'Chưa thanh toán', NULL),
(35, 105000, N'Quá hạn ' + CAST(DATEDIFF(DAY,'2026-04-01', CAST(GETDATE() AS DATE)) AS NVARCHAR) + N' ngày', N'Chưa thanh toán', NULL),
(36,  95000, N'Quá hạn ' + CAST(DATEDIFF(DAY,'2026-04-03', CAST(GETDATE() AS DATE)) AS NVARCHAR) + N' ngày', N'Chưa thanh toán', NULL),
(37,  85000, N'Quá hạn ' + CAST(DATEDIFF(DAY,'2026-04-05', CAST(GETDATE() AS DATE)) AS NVARCHAR) + N' ngày', N'Chưa thanh toán', NULL);
GO

-- ============================================================
-- 7. KIỂM TRA KẾT QUẢ
-- ============================================================
SELECT N'Thể loại'  AS [Bảng], COUNT(*) AS [Số dòng] FROM THE_LOAI   UNION ALL
SELECT N'Sách',                               COUNT(*) FROM SACH       UNION ALL
SELECT N'Nhân viên',                          COUNT(*) FROM NHAN_VIEN  UNION ALL
SELECT N'Thành viên',                         COUNT(*) FROM THANH_VIEN UNION ALL
SELECT N'Phiếu mượn',                         COUNT(*) FROM MUON_SACH  UNION ALL
SELECT N'Phiếu phạt',                         COUNT(*) FROM PHAT;

SELECT * FROM vw_ThongKeSach;
SELECT * FROM vw_DangMuon ORDER BY SoNgayTreHan DESC;
GO
