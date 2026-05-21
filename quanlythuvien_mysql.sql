-- =========================================================================
--  HỆ THỐNG QUẢN LÝ THƯ VIỆN - PHIÊN BẢN MYSQL
--  Tác giả: Claude | Ngày tạo: 2026
-- =========================================================================

-- 1. TẠO CƠ SỞ DỮ LIỆU
-- =========================================================================
CREATE DATABASE IF NOT EXISTS QuanLyThuVien 
    CHARACTER SET utf8mb4 
    COLLATE utf8mb4_unicode_ci;

USE QuanLyThuVien;

-- Tắt kiểm tra khóa ngoại tạm thời để xóa bảng cũ nếu có
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS PHAT;
DROP TABLE IF EXISTS MUON_SACH;
DROP TABLE IF EXISTS SACH;
DROP TABLE IF EXISTS THANH_VIEN;
DROP TABLE IF EXISTS NHAN_VIEN;
DROP TABLE IF EXISTS THE_LOAI;
SET FOREIGN_KEY_CHECKS = 1;

-- =========================================================================
-- 2. TẠO CÁC BẢNG DỮ LIỆU
-- =========================================================================

-- Bảng Thể Loại Sách
CREATE TABLE THE_LOAI (
    MaTheLoai   INT AUTO_INCREMENT PRIMARY KEY,
    TenTheLoai  VARCHAR(100)   NOT NULL,
    MoTa        VARCHAR(500)   NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng Sách
CREATE TABLE SACH (
    MaSach        INT AUTO_INCREMENT PRIMARY KEY,
    TenSach       VARCHAR(300)   NOT NULL,
    TacGia        VARCHAR(200)   NOT NULL,
    NhaXuatBan    VARCHAR(200)   NULL,
    NamXuatBan    INT             NULL,
    MaTheLoai     INT             NOT NULL,
    SoLuong       INT             NOT NULL DEFAULT 0,
    SoLuongConLai INT             NOT NULL DEFAULT 0,
    GiaTri        DECIMAL(12, 0)  NULL,
    CONSTRAINT FK_SACH_THELOAI FOREIGN KEY (MaTheLoai)
        REFERENCES THE_LOAI (MaTheLoai) ON DELETE CASCADE,
    CONSTRAINT CHK_NamXuatBan CHECK (NamXuatBan BETWEEN 1900 AND 2100),
    CONSTRAINT CHK_SoLuong CHECK (SoLuong >= 0),
    CONSTRAINT CHK_SoLuongConLai CHECK (SoLuongConLai >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng Nhân Viên
CREATE TABLE NHAN_VIEN (
    MaNV        INT AUTO_INCREMENT PRIMARY KEY,
    HoTen       VARCHAR(150)   NOT NULL,
    ChucVu      VARCHAR(100)   NOT NULL DEFAULT 'Thủ thư',
    TaiKhoan    VARCHAR(50)     NOT NULL UNIQUE,
    MatKhau     VARCHAR(256)    NOT NULL,  -- Lưu dạng hash/plain text
    NgayTao     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng Thành Viên
CREATE TABLE THANH_VIEN (
    MaTV            INT AUTO_INCREMENT PRIMARY KEY,
    HoTen           VARCHAR(150)   NOT NULL,
    Email           VARCHAR(200)    NOT NULL UNIQUE,
    SoDienThoai     VARCHAR(20)     NULL,
    DiaChi          VARCHAR(500)   NULL,
    NgayDangKy      DATE            NOT NULL DEFAULT (CURRENT_DATE),
    NgayHetHan      DATE            NOT NULL,
    TrangThai       VARCHAR(20)    NOT NULL DEFAULT 'Hoạt động',
    CONSTRAINT CHK_TV_TrangThai CHECK (TrangThai IN ('Hoạt động', 'Tạm khóa', 'Hết hạn'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng Mượn Sách
CREATE TABLE MUON_SACH (
    MaMuon          INT AUTO_INCREMENT PRIMARY KEY,
    MaTV            INT             NOT NULL,
    MaSach          INT             NOT NULL,
    MaNV_Duyet      INT             NULL,   -- Nhân viên duyệt mượn
    NgayMuon        DATE            NOT NULL DEFAULT (CURRENT_DATE),
    NgayHenTra      DATE            NOT NULL,
    NgayTraThuc     DATE            NULL,
    TrangThai       VARCHAR(30)    NOT NULL DEFAULT 'Đang mượn',
    GhiChu          VARCHAR(500)   NULL,
    CONSTRAINT FK_MUON_THANHVIEN FOREIGN KEY (MaTV)
        REFERENCES THANH_VIEN (MaTV) ON DELETE CASCADE,
    CONSTRAINT FK_MUON_SACH FOREIGN KEY (MaSach)
        REFERENCES SACH (MaSach) ON DELETE CASCADE,
    CONSTRAINT FK_MUON_NHANVIEN FOREIGN KEY (MaNV_Duyet)
        REFERENCES NHAN_VIEN (MaNV) ON DELETE SET NULL,
    CONSTRAINT CHK_MS_TrangThai CHECK (TrangThai IN ('Đang mượn', 'Đã trả', 'Quá hạn', 'Mất sách'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng Phạt
CREATE TABLE PHAT (
    MaPhat              INT AUTO_INCREMENT PRIMARY KEY,
    MaMuon              INT             NOT NULL UNIQUE,  -- 1 lần mượn -> tối đa 1 phiếu phạt
    SoTienPhat          DECIMAL(12, 0)  NOT NULL DEFAULT 0,
    LyDo                VARCHAR(300)   NOT NULL,
    NgayLap             DATE            NOT NULL DEFAULT (CURRENT_DATE),
    TrangThaiThanhToan  VARCHAR(20)    NOT NULL DEFAULT 'Chưa thanh toán',
    NgayThanhToan       DATE            NULL,
    CONSTRAINT FK_PHAT_MUON FOREIGN KEY (MaMuon)
        REFERENCES MUON_SACH (MaMuon) ON DELETE CASCADE,
    CONSTRAINT CHK_P_TrangThaiThanhToan CHECK (TrangThaiThanhToan IN ('Chưa thanh toán', 'Đã thanh toán'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================================================================
-- 3. TẠO INDEX (Tăng hiệu năng truy vấn)
-- =========================================================================
CREATE INDEX IX_SACH_TENGUIA         ON SACH (TenSach);
CREATE INDEX IX_SACH_TACGIA          ON SACH (TacGia);
CREATE INDEX IX_MUON_MATHANHVIEN     ON MUON_SACH (MaTV);
CREATE INDEX IX_MUON_MASACH          ON MUON_SACH (MaSach);
CREATE INDEX IX_MUON_TRANGTHAI       ON MUON_SACH (TrangThai);
CREATE INDEX IX_THANHVIEN_EMAIL      ON THANH_VIEN (Email);

-- =========================================================================
-- 4. TẠO TRIGGERS (Tự động cập nhật số lượng sách trong MySQL)
-- =========================================================================
DELIMITER //

-- Trigger: Giảm số lượng sách còn lại khi thêm phiếu mượn mới
CREATE TRIGGER trg_MuonSach_Insert
AFTER INSERT ON MUON_SACH
FOR EACH ROW
BEGIN
    UPDATE SACH
    SET SoLuongConLai = SoLuongConLai - 1
    WHERE MaSach = NEW.MaSach AND SoLuongConLai > 0;
END //

-- Trigger: Tăng số lượng sách trả lại khi cập nhật trạng thái phiếu mượn thành 'Đã trả'
CREATE TRIGGER trg_TraSach_Update
AFTER UPDATE ON MUON_SACH
FOR EACH ROW
BEGIN
    IF NEW.TrangThai = 'Đã trả' AND OLD.TrangThai IN ('Đang mượn', 'Quá hạn') THEN
        UPDATE SACH
        SET SoLuongConLai = SoLuongConLai + 1
        WHERE MaSach = NEW.MaSach;
    END IF;
END //

DELIMITER ;

-- =========================================================================
-- 5. CHÈN DỮ LIỆU MẪU ĐẦY ĐỦ (30 thành viên, 50 sách, 40 phiếu mượn, phạt...)
-- =========================================================================

-- 5.1. THỂ LOẠI SÁCH (10 thể loại)
INSERT INTO THE_LOAI (TenTheLoai, MoTa) VALUES
('Văn học Việt Nam',       'Tiểu thuyết, truyện ngắn, thơ ca của các tác giả Việt Nam'),
('Văn học nước ngoài',     'Tác phẩm văn học dịch từ các ngôn ngữ nước ngoài'),
('Kỹ thuật - Công nghệ',   'Lập trình, điện tử, cơ khí, trí tuệ nhân tạo'),
('Kinh tế - Quản trị',     'Quản trị kinh doanh, tài chính, marketing, khởi nghiệp'),
('Khoa học tự nhiên',      'Vật lý, hóa học, sinh học, toán học'),
('Lịch sử - Địa lý',       'Lịch sử Việt Nam, lịch sử thế giới, địa lý'),
('Tâm lý - Kỹ năng sống',  'Phát triển bản thân, kỹ năng mềm, tâm lý học'),
('Thiếu nhi',              'Sách dành cho trẻ em và thiếu niên'),
('Triết học - Tôn giáo',   'Triết học Đông Tây, tôn giáo, tư tưởng'),
('Y học - Sức khỏe',       'Y học thường thức, dinh dưỡng, sức khỏe');

-- 5.2. SÁCH (50 cuốn)
INSERT INTO SACH (TenSach, TacGia, NhaXuatBan, NamXuatBan, MaTheLoai, SoLuong, SoLuongConLai, GiaTri) VALUES
-- Văn học Việt Nam (MaTheLoai = 1)
('Dế Mèn Phiêu Lưu Ký',           'Tô Hoài',             'NXB Kim Đồng',        1941, 1, 5, 5, 65000),
('Số Đỏ',                          'Vũ Trọng Phụng',      'NXB Văn Học',         1936, 1, 4, 4, 75000),
('Tắt Đèn',                        'Ngô Tất Tố',          'NXB Văn Học',         1939, 1, 3, 3, 68000),
('Chí Phèo',                       'Nam Cao',             'NXB Văn Học',         1941, 1, 6, 6, 55000),
('Truyện Kiều',                    'Nguyễn Du',           'NXB Giáo Dục',        2020, 1, 8, 8, 72000),
('Nỗi Buồn Chiến Tranh',           'Bảo Ninh',            'NXB Hội Nhà Văn',     1990, 1, 4, 4, 89000),
('Mắt Biếc',                       'Nguyễn Nhật Ánh',     'NXB Trẻ',             1990, 1, 7, 7, 95000),
('Cho Tôi Xin Một Vé Đi Tuổi Thơ', 'Nguyễn Nhật Ánh',   'NXB Trẻ',             2008, 1, 6, 6, 88000),
('Đất Rừng Phương Nam',            'Đoàn Giỏi',           'NXB Kim Đồng',        1957, 1, 5, 5, 79000),
('Lão Hạc',                        'Nam Cao',             'NXB Văn Học',         1943, 1, 4, 4, 52000),

-- Văn học nước ngoài (MaTheLoai = 2)
('Nhà Giả Kim',                    'Paulo Coelho',        'NXB Hội Nhà Văn',     1988, 2, 8, 8, 105000),
('Đắc Nhân Tâm',                   'Dale Carnegie',       'NXB Tổng Hợp TP.HCM', 1936, 2, 10, 10, 88000),
('Chiến Tranh Và Hòa Bình',        'Leo Tolstoy',         'NXB Văn Học',         2019, 2, 3, 3, 215000),
('Tội Ác Và Hình Phạt',            'Fyodor Dostoevsky',   'NXB Văn Học',         2018, 2, 4, 4, 185000),
('Những Người Khốn Khổ',           'Victor Hugo',         'NXB Văn Học',         2017, 2, 5, 5, 195000),
('Bố Già',                         'Mario Puzo',          'NXB Hội Nhà Văn',     1969, 2, 6, 6, 145000),
('Harry Potter Và Hòn Đá Phù Thủy','J.K. Rowling',        'NXB Trẻ',             1997, 2, 9, 9, 125000),
('Giết Con Chim Nhại',             'Harper Lee',          'NXB Văn Học',         1960, 2, 4, 4, 115000),

-- Kỹ thuật - Công nghệ (MaTheLoai = 3)
('Clean Code',                     'Robert C. Martin',    'Prentice Hall',       2008, 3, 5, 5, 380000),
('Lập Trình Python Từ Cơ Bản',     'Nguyễn Văn Hưng',    'NXB Thông Tin',       2022, 3, 6, 6, 135000),
('JavaScript: The Good Parts',     'Douglas Crockford',   'O\'Reilly Media',     2008, 3, 4, 4, 295000),
('Thiết Kế Hướng Đối Tượng',       'Trần Minh Tuấn',      'NXB KHKT',            2020, 3, 5, 5, 178000),
('Trí Tuệ Nhân Tạo - Nhập Môn',   'Stuart Russell',      'NXB ĐHQG',            2021, 3, 4, 4, 320000),
('Docker Deep Dive',               'Nigel Poulton',       'NXB Lao Động',        2020, 3, 3, 3, 245000),

-- Kinh tế - Quản trị (MaTheLoai = 4)
('Tư Duy Nhanh Và Chậm',           'Daniel Kahneman',     'NXB Thế Giới',        2011, 4, 7, 7, 135000),
('Khởi Nghiệp Tinh Gọn',           'Eric Ries',           'NXB Lao Động XH',     2011, 4, 6, 6, 118000),
('Từ Tốt Đến Vĩ Đại',              'Jim Collins',         'NXB Trẻ',             2001, 4, 5, 5, 145000),
('Cha Giàu Cha Nghèo',             'Robert Kiyosaki',     'NXB Trẻ',             1997, 4, 12, 12, 98000),
('Marketing Căn Bản',              'Philip Kotler',       'NXB Lao Động',        2017, 4, 8, 8, 225000),
('Nghệ Thuật Bán Hàng Bậc Cao',    'Zig Ziglar',          'NXB Tổng Hợp',        2015, 4, 5, 5, 112000),

-- Khoa học tự nhiên (MaTheLoai = 5)
('Vật Lý Vui',                     'Yakov Perelman',      'NXB Giáo Dục',        2013, 5, 6, 6, 85000),
('Lược Sử Thời Gian',              'Stephen Hawking',     'NXB Trẻ',             1988, 5, 7, 7, 105000),
('Genome - Câu Chuyện Của 23 Đôi', 'Matt Ridley',         'NXB Trẻ',             1999, 5, 4, 4, 128000),
('Toán Học Vui Vẻ',                'Lê Nguyên Long',      'NXB Giáo Dục',        2019, 5, 8, 8, 68000),

-- Lịch sử - Địa lý (MaTheLoai = 6)
('Lịch Sử Việt Nam Bằng Tranh',    'Trần Bạch Đằng',      'NXB Trẻ',             2000, 6, 10, 10, 125000),
('Sapiens - Lược Sử Loài Người',   'Yuval Noah Harari',   'NXB Tri Thức',        2011, 6, 9, 9, 179000),
('Đế Quốc Mông Cổ',               'Jack Weatherford',    'NXB Hội Nhà Văn',     2004, 6, 4, 4, 145000),

-- Tâm lý - Kỹ năng sống (MaTheLoai = 7)
('7 Thói Quen Hiệu Quả',           'Stephen Covey',       'NXB Tổng Hợp',        1989, 7, 10, 10, 115000),
('Sức Mạnh Của Hiện Tại',          'Eckhart Tolle',       'NXB Hội Nhà Văn',     1997, 7, 6, 6, 108000),
('Người Bán Hàng Giỏi Nhất TG',   'Og Mandino',          'NXB Tổng Hợp',        1968, 7, 7, 7, 95000),
('Mindset - Tâm Lý Học Thành Công','Carol S. Dweck',      'NXB Lao Động XH',     2006, 7, 8, 8, 118000),
('Đừng Bao Giờ Đi Ăn Một Mình',   'Keith Ferrazzi',      'NXB Trẻ',             2005, 7, 5, 5, 102000),

-- Thiếu nhi (MaTheLoai = 8)
('Doraemon - Tập 1',               'Fujiko F. Fujio',     'NXB Kim Đồng',        1969, 8, 15, 15, 25000),
('Thám Tử Lừng Danh Conan - T1',  'Gosho Aoyama',        'NXB Kim Đồng',        1994, 8, 12, 12, 28000),
('Hoàng Tử Bé',                    'Antoine de St-Exupéry','NXB Hội Nhà Văn',   1943, 8, 8, 8, 75000),

-- Triết học - Tôn giáo (MaTheLoai = 9)
('Suối Nguồn',                    'Ayn Rand',            'NXB Văn Học',         2016, 9, 4, 4, 165000),
('Thế Giới Của Sophie',           'Jostein Gaarder',     'NXB Hội Nhà Văn',     2019, 9, 6, 6, 155000),
('Muôn Kiếp Nhân Sinh',           'Nguyên Phong',        'NXB Tổng Hợp',        2020, 9, 7, 7, 128000),

-- Y học - Sức khỏe (MaTheLoai = 10)
('Sức Khỏe Trong Tầm Tay',        'Bác Sĩ Nguyễn Lân Đính','NXB Y Học',        2018, 10, 6, 6, 95000),
('Dinh Dưỡng Cho Não Bộ',         'Lisa Mosconi',        'NXB Lao Động',        2020, 10, 5, 5, 135000);

-- 5.3. NHÂN VIÊN (5 người)
INSERT INTO NHAN_VIEN (HoTen, ChucVu, TaiKhoan, MatKhau) VALUES
('Trần Thị Hoa',       'Quản lý',      'hoa.tran',     'hash_123456'),
('Nguyễn Văn Bình',    'Thủ thư',      'binh.nv',      'hash_123456'),
('Lê Thị Mai',         'Thủ thư',      'mai.lt',       'hash_123456'),
('Phạm Quốc Hùng',    'Thủ thư',      'hung.pq',      'hash_123456'),
('Vũ Thị Lan',         'Thủ kho',      'lan.vt',       'hash_123456');

-- 5.4. THÀNH VIÊN (30 người)
INSERT INTO THANH_VIEN (HoTen, Email, SoDienThoai, DiaChi, NgayDangKy, NgayHetHan, TrangThai) VALUES
('Nguyễn Minh Tuấn',   'tuan.nm@gmail.com',    '0901234567', '12 Lý Thường Kiệt, Hoàn Kiếm, Hà Nội',     '2024-01-10', '2026-12-31', 'Hoạt động'),
('Trần Thị Thu Hà',    'ha.ttt@gmail.com',     '0912345678', '45 Nguyễn Huệ, Q1, TP.HCM',                '2024-02-15', '2026-06-30', 'Hoạt động'),
('Lê Văn Đức',         'duc.lv@yahoo.com',     '0923456789', '78 Trần Phú, Hải Châu, Đà Nẵng',           '2024-01-20', '2026-09-15', 'Hoạt động'),
('Phạm Thu Hằng',      'hang.pt@gmail.com',    '0934567890', '23 Điện Biên Phủ, Bình Thạnh, TP.HCM',     '2024-03-05', '2026-03-04', 'Hoạt động'),
('Hoàng Đức Anh',      'anh.hd@gmail.com',     '0945678901', '56 Láng Hạ, Đống Đa, Hà Nội',              '2024-01-08', '2027-01-07', 'Hoạt động'),
('Vũ Thị Ngọc',        'ngoc.vt@gmail.com',    '0956789012', '89 Bạch Đằng, Hai Bà Trưng, Hà Nội',       '2024-04-12', '2026-04-11', 'Hoạt động'),
('Đặng Văn Long',      'long.dv@gmail.com',    '0967890123', '34 Nguyễn Thị Minh Khai, Q3, TP.HCM',      '2024-02-28', '2025-12-31', 'Hoạt động'),
('Bùi Thị Lan',        'lan.bt@gmail.com',     '0978901234', '67 Phan Đình Phùng, Ba Đình, Hà Nội',      '2024-05-20', '2026-05-19', 'Hoạt động'),
('Ngô Quang Minh',     'minh.nq@gmail.com',    '0989012345', '12 Lê Duẩn, Hải Châu, Đà Nẵng',            '2024-03-15', '2026-03-14', 'Hoạt động'),
('Đinh Thị Phương',    'phuong.dt@gmail.com',  '0990123456', '45 Hoàng Hoa Thám, Tây Hồ, Hà Nội',        '2024-06-01', '2026-05-31', 'Hoạt động'),
('Trương Văn Khoa',    'khoa.tv@gmail.com',    '0901111222', '78 Cách Mạng Tháng 8, Q10, TP.HCM',         '2024-01-25', '2025-06-30', 'Hoạt động'),
('Lý Thị Thúy',        'thuy.lt@gmail.com',    '0912222333', '23 Nguyễn Trãi, Thanh Xuân, Hà Nội',       '2024-07-10', '2026-07-09', 'Hoạt động'),
('Phan Hữu Nghĩa',     'nghia.ph@gmail.com',   '0923333444', '56 Trương Định, Hai Bà Trưng, Hà Nội',     '2024-02-10', '2024-12-31', 'Hết hạn'),
('Cao Thị Mỹ Linh',    'linh.ctm@gmail.com',   '0934444555', '89 Đinh Tiên Hoàng, Q1, TP.HCM',           '2024-08-05', '2026-08-04', 'Hoạt động'),
('Dương Văn Tùng',     'tung.dv@gmail.com',    '0945555666', '34 Kim Mã, Ba Đình, Hà Nội',                '2024-01-30', '2025-01-29', 'Tạm khóa'),
('Hồ Thị Bích Ngọc',   'ngoc.htb@gmail.com',   '0956666777', '67 Lê Lợi, Hải Châu, Đà Nẵng',             '2024-09-12', '2026-09-11', 'Hoạt động'),
('Mai Xuân Hùng',      'hung.mx@gmail.com',    '0967777888', '12 Bà Triệu, Hoàn Kiếm, Hà Nội',           '2024-04-18', '2026-04-17', 'Hoạt động'),
('Lưu Thị Hương',      'huong.lt@gmail.com',   '0978888999', '45 Phạm Ngọc Thạch, Q3, TP.HCM',           '2024-10-01', '2026-09-30', 'Hoạt động'),
('Tạ Quang Trung',     'trung.tq@gmail.com',   '0989999000', '78 Giảng Võ, Ba Đình, Hà Nội',              '2024-03-22', '2026-03-21', 'Hoạt động'),
('Nguyễn Thị Hồng',    'hong.ntt@gmail.com',   '0900000111', '23 Phan Chu Trinh, Hoàn Kiếm, Hà Nội',     '2024-11-15', '2026-11-14', 'Hoạt động'),
('Trần Đức Việt',      'viet.td@gmail.com',    '0911111222', '56 Nguyễn Văn Cừ, Q5, TP.HCM',             '2024-05-30', '2026-05-29', 'Hoạt động'),
('Vương Thị Thu',      'thu.vt@gmail.com',     '0922222333', '89 Chùa Bộc, Đống Đa, Hà Nội',             '2024-12-01', '2026-11-30', 'Hoạt động'),
('Đinh Văn Sơn',       'son.dv@gmail.com',     '0933333444', '34 Điện Biên Phủ, Chính Gián, Đà Nẵng',    '2024-06-15', '2026-06-14', 'Hoạt động'),
('Bạch Thị Tuyết',     'tuyet.bt@gmail.com',   '0944444555', '67 Lý Nam Đế, Hoàn Kiếm, Hà Nội',          '2025-01-10', '2027-01-09', 'Hoạt động'),
('Phùng Văn Đạt',      'dat.pv@gmail.com',     '0955555666', '12 Võ Thị Sáu, Q3, TP.HCM',                '2025-02-05', '2027-02-04', 'Hoạt động'),
('Nghiêm Thị Nga',     'nga.nt@gmail.com',     '0966666777', '45 Tôn Đức Thắng, Đống Đa, Hà Nội',        '2025-01-20', '2027-01-19', 'Hoạt động'),
('Lê Quang Vinh',      'vinh.lq@gmail.com',    '0977777888', '78 Đường Thành, Hoàn Kiếm, Hà Nội',        '2025-03-01', '2027-02-28', 'Hoạt động'),
('Đoàn Thị Cẩm Ly',   'ly.dtc@gmail.com',     '0988888999', '23 Lê Văn Lương, Cầu Giấy, Hà Nội',        '2025-02-14', '2027-02-13', 'Hoạt động'),
('Khổng Văn Thắng',    'thang.kv@gmail.com',   '0999999000', '56 Đội Cấn, Ba Đình, Hà Nội',               '2025-03-15', '2027-03-14', 'Hoạt động'),
('Chu Thị Diệu Linh',  'linh.ctd@gmail.com',   '0900001111', '89 Nguyễn Chí Thanh, Đống Đa, Hà Nội',     '2025-04-01', '2027-03-31', 'Hoạt động');

-- 5.5. PHIẾU MƯỢN SÁCH (40 phiếu)
-- Lưu ý: Chèn trực tiếp và không kích hoạt lại logic trừ số lượng sách của trigger (sẽ cập nhật đồng bộ bên dưới)
INSERT INTO MUON_SACH (MaTV, MaSach, MaNV_Duyet, NgayMuon, NgayHenTra, NgayTraThuc, TrangThai) VALUES
-- Đã trả (lịch sử)
(1,  11, 2, '2025-10-01', '2025-10-15', '2025-10-13', 'Đã trả'),
(2,  12, 2, '2025-10-03', '2025-10-17', '2025-10-16', 'Đã trả'),
(3,  19, 3, '2025-10-05', '2025-10-19', '2025-10-20', 'Đã trả'),
(4,  28, 2, '2025-10-10', '2025-10-24', '2025-10-24', 'Đã trả'),
(5,  37, 3, '2025-10-12', '2025-10-26', '2025-10-25', 'Đã trả'),
(6,   1, 2, '2025-10-15', '2025-10-29', '2025-10-28', 'Đã trả'),
(7,  36, 4, '2025-10-18', '2025-11-01', '2025-11-05', 'Đã trả'),
(8,  17, 2, '2025-10-20', '2025-11-03', '2025-11-03', 'Đã trả'),
(9,  25, 3, '2025-10-22', '2025-11-05', '2025-11-04', 'Đã trả'),
(10, 42, 2, '2025-10-25', '2025-11-08', '2025-11-10', 'Đã trả'),
(11,  7, 3, '2025-11-01', '2025-11-15', '2025-11-14', 'Đã trả'),
(12, 32, 4, '2025-11-05', '2025-11-19', '2025-11-19', 'Đã trả'),
(13, 13, 2, '2025-11-08', '2025-11-22', '2025-11-21', 'Đã trả'),
(14, 20, 3, '2025-11-10', '2025-11-24', '2025-11-30', 'Đã trả'),
(15, 44, 2, '2025-11-12', '2025-11-26', '2025-11-26', 'Đã trả'),
(1,  38, 2, '2025-11-15', '2025-11-29', '2025-11-28', 'Đã trả'),
(2,  29, 3, '2025-11-18', '2025-12-02', '2025-12-01', 'Đã trả'),
(3,   4, 4, '2025-11-20', '2025-12-04', '2025-12-06', 'Đã trả'),
(16,  8, 2, '2025-12-01', '2025-12-15', '2025-12-14', 'Đã trả'),
(17, 22, 3, '2025-12-03', '2025-12-17', '2025-12-17', 'Đã trả'),
(18, 33, 2, '2025-12-05', '2025-12-19', '2025-12-18', 'Đã trả'),
(19,  5, 4, '2025-12-08', '2025-12-22', '2025-12-22', 'Đã trả'),
(20, 47, 2, '2025-12-10', '2025-12-24', '2025-12-23', 'Đã trả'),

-- Đang mượn (hiện tại)
(21, 11, 2, '2026-04-01', '2026-04-22', NULL, 'Đang mượn'),
(22, 19, 3, '2026-04-05', '2026-04-26', NULL, 'Đang mượn'),
(23, 36, 2, '2026-04-08', '2026-04-29', NULL, 'Đang mượn'),
(24, 28, 4, '2026-04-10', '2026-05-01', NULL, 'Đang mượn'),
(25, 12, 2, '2026-04-12', '2026-05-03', NULL, 'Đang mượn'),
(26, 43, 3, '2026-04-15', '2026-05-06', NULL, 'Đang mượn'),
(27,  7, 2, '2026-04-16', '2026-05-07', NULL, 'Đang mượn'),
(28, 25, 4, '2026-04-18', '2026-05-09', NULL, 'Đang mượn'),
(29, 17, 2, '2026-04-20', '2026-05-11', NULL, 'Đang mượn'),
(30, 45, 3, '2026-04-21', '2026-05-12', NULL, 'Đang mượn'),

-- Quá hạn (chưa trả)
(1,   2, 2, '2026-03-15', '2026-03-29', NULL, 'Đang mượn'),
(4,  14, 3, '2026-03-18', '2026-04-01', NULL, 'Đang mượn'),
(6,  23, 2, '2026-03-20', '2026-04-03', NULL, 'Đang mượn'),
(9,  39, 4, '2026-03-22', '2026-04-05', NULL, 'Đang mượn'),
(11, 31, 2, '2026-03-25', '2026-04-08', NULL, 'Đang mượn'),
(14, 48, 3, '2026-03-28', '2026-04-11', NULL, 'Đang mượn'),
(16, 16, 2, '2026-04-01', '2026-04-15', NULL, 'Đang mượn');

-- Cập nhật trạng thái 'Quá hạn' dựa trên ngày hẹn trả
UPDATE MUON_SACH
SET TrangThai = 'Quá hạn'
WHERE NgayHenTra < CURDATE()
  AND TrangThai = 'Đang mượn'
  AND NgayTraThuc IS NULL;

-- Đồng bộ SoLuongConLai của sách dựa trên số sách đang được mượn/quá hạn
UPDATE SACH s
SET s.SoLuongConLai = s.SoLuong - (
    SELECT COUNT(*) FROM MUON_SACH m
    WHERE m.MaSach = s.MaSach AND m.TrangThai IN ('Đang mượn', 'Quá hạn')
);

-- 5.6. PHIẾU PHẠT (cho các lần trả trễ và quá hạn)
INSERT INTO PHAT (MaMuon, SoTienPhat, LyDo, TrangThaiThanhToan, NgayThanhToan) VALUES
(3,  5000,  'Trả sách trễ 1 ngày',  'Đã thanh toán', '2025-10-20'),
(7,  20000, 'Trả sách trễ 4 ngày',  'Đã thanh toán', '2025-11-05'),
(10, 10000, 'Trả sách trễ 2 ngày',  'Đã thanh toán', '2025-11-10'),
(14, 30000, 'Trả sách trễ 6 ngày',  'Đã thanh toán', '2025-11-30'),
(18, 10000, 'Trả sách trễ 2 ngày',  'Đã thanh toán', '2025-12-06'),
-- Các phiếu phạt quá hạn chưa thanh toán (tính số tiền tự động bằng ngày trễ hạn thực tế)
(34, DATEDIFF(CURDATE(), '2026-03-29') * 5000, CONCAT('Quá hạn ', DATEDIFF(CURDATE(), '2026-03-29'), ' ngày'), 'Chưa thanh toán', NULL),
(35, DATEDIFF(CURDATE(), '2026-04-01') * 5000, CONCAT('Quá hạn ', DATEDIFF(CURDATE(), '2026-04-01'), ' ngày'), 'Chưa thanh toán', NULL),
(36, DATEDIFF(CURDATE(), '2026-04-03') * 5000, CONCAT('Quá hạn ', DATEDIFF(CURDATE(), '2026-04-03'), ' ngày'), 'Chưa thanh toán', NULL),
(37, DATEDIFF(CURDATE(), '2026-04-05') * 5000, CONCAT('Quá hạn ', DATEDIFF(CURDATE(), '2026-04-05'), ' ngày'), 'Chưa thanh toán', NULL);

-- =========================================================================
-- 6. TẠO CÁC VIEWS (Hỗ trợ thống kê dữ liệu như SQL Server)
-- =========================================================================

-- View: Danh sách đang mượn kèm chi tiết thành viên & trễ hạn
CREATE OR REPLACE VIEW vw_DangMuon AS
SELECT
    m.MaMuon,
    tv.HoTen       AS TenThanhVien,
    tv.Email,
    s.TenSach,
    s.TacGia,
    m.NgayMuon,
    m.NgayHenTra,
    DATEDIFF(CURDATE(), m.NgayHenTra) AS SoNgayTreHan,
    m.TrangThai
FROM MUON_SACH m
JOIN THANH_VIEN tv ON tv.MaTV   = m.MaTV
JOIN SACH       s  ON s.MaSach  = m.MaSach
WHERE m.TrangThai IN ('Đang mượn', 'Quá hạn');

-- View: Thống kê sách theo thể loại
CREATE OR REPLACE VIEW vw_ThongKeSach AS
SELECT
    tl.TenTheLoai,
    COUNT(s.MaSach)     AS TongSoSach,
    COALESCE(SUM(s.SoLuong), 0)      AS TongSoLuong,
    COALESCE(SUM(s.SoLuongConLai), 0) AS SoLuongConLai,
    COALESCE(SUM(s.SoLuong - s.SoLuongConLai), 0) AS DangMuon
FROM THE_LOAI tl
LEFT JOIN SACH s ON s.MaTheLoai = tl.MaTheLoai
GROUP BY tl.MaTheLoai, tl.TenTheLoai;

-- =========================================================================
-- 7. XÁC NHẬN CHÈN DỮ LIỆU THÀNH CÔNG
-- =========================================================================
SELECT 'Thể loại'  AS `Bảng`, COUNT(*) AS `Số dòng` FROM THE_LOAI   UNION ALL
SELECT 'Sách',                               COUNT(*) FROM SACH       UNION ALL
SELECT 'Nhân viên',                          COUNT(*) FROM NHAN_VIEN  UNION ALL
SELECT 'Thành viên',                         COUNT(*) FROM THANH_VIEN UNION ALL
SELECT 'Phiếu mượn',                         COUNT(*) FROM MUON_SACH  UNION ALL
SELECT 'Phiếu phạt',                         COUNT(*) FROM PHAT;
