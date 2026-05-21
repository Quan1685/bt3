-- ============================================================
--  HỆ THỐNG QUẢN LÝ THƯ VIỆN - SQL SERVER
--  Tác giả: Claude | Ngày tạo: 2026
-- ============================================================

-- 1. TẠO DATABASE
-- ============================================================
CREATE DATABASE QuanLyThuVien
    COLLATE Vietnamese_CI_AS;
GO

USE QuanLyThuVien;
GO

-- ============================================================
-- 2. TẠO CÁC BẢNG
-- ============================================================

-- Bảng Thể Loại Sách
CREATE TABLE THE_LOAI (
    MaTheLoai   INT             IDENTITY(1,1) PRIMARY KEY,
    TenTheLoai  NVARCHAR(100)   NOT NULL,
    MoTa        NVARCHAR(500)   NULL
);
GO

-- Bảng Sách
CREATE TABLE SACH (
    MaSach        INT             IDENTITY(1,1) PRIMARY KEY,
    TenSach       NVARCHAR(300)   NOT NULL,
    TacGia        NVARCHAR(200)   NOT NULL,
    NhaXuatBan    NVARCHAR(200)   NULL,
    NamXuatBan    INT             NULL CHECK (NamXuatBan BETWEEN 1900 AND 2100),
    MaTheLoai     INT             NOT NULL,
    SoLuong       INT             NOT NULL DEFAULT 0 CHECK (SoLuong >= 0),
    SoLuongConLai INT             NOT NULL DEFAULT 0 CHECK (SoLuongConLai >= 0),
    GiaTri        DECIMAL(12, 0)  NULL,
    CONSTRAINT FK_SACH_THELOAI FOREIGN KEY (MaTheLoai)
        REFERENCES THE_LOAI (MaTheLoai)
);
GO

-- Bảng Nhân Viên
CREATE TABLE NHAN_VIEN (
    MaNV        INT             IDENTITY(1,1) PRIMARY KEY,
    HoTen       NVARCHAR(150)   NOT NULL,
    ChucVu      NVARCHAR(100)   NOT NULL DEFAULT N'Thủ thư',
    TaiKhoan    VARCHAR(50)     NOT NULL UNIQUE,
    MatKhau     VARCHAR(256)    NOT NULL,  -- Lưu dạng hash
    NgayTao     DATETIME        NOT NULL DEFAULT GETDATE()
);
GO

-- Bảng Thành Viên
CREATE TABLE THANH_VIEN (
    MaTV            INT             IDENTITY(1,1) PRIMARY KEY,
    HoTen           NVARCHAR(150)   NOT NULL,
    Email           VARCHAR(200)    NOT NULL UNIQUE,
    SoDienThoai     VARCHAR(20)     NULL,
    DiaChi          NVARCHAR(500)   NULL,
    NgayDangKy      DATE            NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    NgayHetHan      DATE            NOT NULL,
    TrangThai       NVARCHAR(20)    NOT NULL DEFAULT N'Hoạt động'
        CHECK (TrangThai IN (N'Hoạt động', N'Tạm khóa', N'Hết hạn'))
);
GO

-- Bảng Mượn Sách
CREATE TABLE MUON_SACH (
    MaMuon          INT             IDENTITY(1,1) PRIMARY KEY,
    MaTV            INT             NOT NULL,
    MaSach          INT             NOT NULL,
    MaNV_Duyet      INT             NULL,   -- Nhân viên duyệt mượn
    NgayMuon        DATE            NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    NgayHenTra      DATE            NOT NULL,
    NgayTraThuc     DATE            NULL,
    TrangThai       NVARCHAR(30)    NOT NULL DEFAULT N'Đang mượn'
        CHECK (TrangThai IN (N'Đang mượn', N'Đã trả', N'Quá hạn', N'Mất sách')),
    GhiChu          NVARCHAR(500)   NULL,
    CONSTRAINT FK_MUON_THANHVIEN FOREIGN KEY (MaTV)
        REFERENCES THANH_VIEN (MaTV),
    CONSTRAINT FK_MUON_SACH FOREIGN KEY (MaSach)
        REFERENCES SACH (MaSach),
    CONSTRAINT FK_MUON_NHANVIEN FOREIGN KEY (MaNV_Duyet)
        REFERENCES NHAN_VIEN (MaNV)
);
GO

-- Bảng Phạt
CREATE TABLE PHAT (
    MaPhat              INT             IDENTITY(1,1) PRIMARY KEY,
    MaMuon              INT             NOT NULL UNIQUE,  -- 1 lần mượn -> 1 phiếu phạt
    SoTienPhat          DECIMAL(12, 0)  NOT NULL DEFAULT 0,
    LyDo                NVARCHAR(300)   NOT NULL,
    NgayLap             DATE            NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    TrangThaiThanhToan  NVARCHAR(20)    NOT NULL DEFAULT N'Chưa thanh toán'
        CHECK (TrangThaiThanhToan IN (N'Chưa thanh toán', N'Đã thanh toán')),
    NgayThanhToan       DATE            NULL,
    CONSTRAINT FK_PHAT_MUON FOREIGN KEY (MaMuon)
        REFERENCES MUON_SACH (MaMuon)
);
GO

-- ============================================================
-- 3. TẠO INDEX (Tăng hiệu năng truy vấn)
-- ============================================================
CREATE INDEX IX_SACH_TENGUIA         ON SACH (TenSach);
CREATE INDEX IX_SACH_TACGIA          ON SACH (TacGia);
CREATE INDEX IX_MUON_MATHANHVIEN     ON MUON_SACH (MaTV);
CREATE INDEX IX_MUON_MASACH          ON MUON_SACH (MaSach);
CREATE INDEX IX_MUON_TRANGTHAI       ON MUON_SACH (TrangThai);
CREATE INDEX IX_THANHVIEN_EMAIL      ON THANH_VIEN (Email);
GO

-- ============================================================
-- 4. TẠO TRIGGER
-- ============================================================

-- Trigger: Giảm số lượng sách còn lại khi mượn
CREATE OR ALTER TRIGGER trg_MuonSach_Insert
ON MUON_SACH
AFTER INSERT
AS
BEGIN
    UPDATE SACH
    SET SoLuongConLai = SoLuongConLai - 1
    WHERE MaSach IN (SELECT MaSach FROM inserted)
      AND SoLuongConLai > 0;
END;
GO

-- Trigger: Tăng số lượng sách còn lại khi trả
CREATE OR ALTER TRIGGER trg_TraSach_Update
ON MUON_SACH
AFTER UPDATE
AS
BEGIN
    IF UPDATE(TrangThai)
    BEGIN
        -- Trường hợp vừa trả sách (không phải mất sách)
        UPDATE SACH
        SET SoLuongConLai = SoLuongConLai + 1
        FROM SACH s
        JOIN inserted i ON s.MaSach = i.MaSach
        JOIN deleted  d ON d.MaMuon = i.MaMuon
        WHERE i.TrangThai = N'Đã trả'
          AND d.TrangThai IN (N'Đang mượn', N'Quá hạn');
    END
END;
GO

-- ============================================================
-- 5. TẠO STORED PROCEDURE
-- ============================================================

-- SP: Tạo phiếu mượn sách
CREATE OR ALTER PROCEDURE sp_MuonSach
    @MaTV       INT,
    @MaSach     INT,
    @MaNV       INT,
    @SoNgayMuon INT = 14      -- Mặc định 14 ngày
AS
BEGIN
    SET NOCOUNT ON;

    -- Kiểm tra thành viên còn hiệu lực
    IF NOT EXISTS (
        SELECT 1 FROM THANH_VIEN
        WHERE MaTV = @MaTV AND TrangThai = N'Hoạt động'
          AND NgayHetHan >= CAST(GETDATE() AS DATE)
    )
    BEGIN
        RAISERROR(N'Thành viên không hợp lệ hoặc đã hết hạn.', 16, 1);
        RETURN;
    END

    -- Kiểm tra sách còn
    IF NOT EXISTS (
        SELECT 1 FROM SACH
        WHERE MaSach = @MaSach AND SoLuongConLai > 0
    )
    BEGIN
        RAISERROR(N'Sách hiện không có sẵn để mượn.', 16, 1);
        RETURN;
    END

    -- Tạo phiếu mượn
    INSERT INTO MUON_SACH (MaTV, MaSach, MaNV_Duyet, NgayHenTra)
    VALUES (@MaTV, @MaSach, @MaNV,
            DATEADD(DAY, @SoNgayMuon, CAST(GETDATE() AS DATE)));

    SELECT SCOPE_IDENTITY() AS MaMuonMoi;
END;
GO

-- SP: Trả sách
CREATE OR ALTER PROCEDURE sp_TraSach
    @MaMuon INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @NgayHenTra DATE, @NgayTraThuc DATE, @MaSach INT;
    DECLARE @SoNgayTre INT, @TienPhat DECIMAL(12,0);

    SELECT @NgayHenTra = NgayHenTra, @MaSach = MaSach
    FROM MUON_SACH
    WHERE MaMuon = @MaMuon AND TrangThai IN (N'Đang mượn', N'Quá hạn');

    IF @NgayHenTra IS NULL
    BEGIN
        RAISERROR(N'Phiếu mượn không tồn tại hoặc đã được xử lý.', 16, 1);
        RETURN;
    END

    SET @NgayTraThuc = CAST(GETDATE() AS DATE);
    SET @SoNgayTre   = DATEDIFF(DAY, @NgayHenTra, @NgayTraThuc);

    -- Cập nhật trạng thái
    UPDATE MUON_SACH
    SET TrangThai = N'Đã trả', NgayTraThuc = @NgayTraThuc
    WHERE MaMuon = @MaMuon;

    -- Tạo phiếu phạt nếu trễ (5.000 VNĐ/ngày)
    IF @SoNgayTre > 0
    BEGIN
        SET @TienPhat = @SoNgayTre * 5000;
        INSERT INTO PHAT (MaMuon, SoTienPhat, LyDo)
        VALUES (@MaMuon, @TienPhat,
                N'Trả sách trễ ' + CAST(@SoNgayTre AS NVARCHAR) + N' ngày');
    END

    SELECT N'Trả sách thành công' AS ThongBao,
           @SoNgayTre AS SoNgayTre,
           ISNULL(@TienPhat, 0) AS TienPhat;
END;
GO

-- ============================================================
-- 6. TẠO VIEW HỮU ÍCH
-- ============================================================

-- View: Danh sách đang mượn (có thông tin chi tiết)
CREATE OR ALTER VIEW vw_DangMuon AS
SELECT
    m.MaMuon,
    tv.HoTen       AS TenThanhVien,
    tv.Email,
    s.TenSach,
    s.TacGia,
    m.NgayMuon,
    m.NgayHenTra,
    DATEDIFF(DAY, m.NgayHenTra, CAST(GETDATE() AS DATE)) AS SoNgayTreHan,
    m.TrangThai
FROM MUON_SACH m
JOIN THANH_VIEN tv ON tv.MaTV   = m.MaTV
JOIN SACH       s  ON s.MaSach  = m.MaSach
WHERE m.TrangThai IN (N'Đang mượn', N'Quá hạn');
GO

-- View: Thống kê sách theo thể loại
CREATE OR ALTER VIEW vw_ThongKeSach AS
SELECT
    tl.TenTheLoai,
    COUNT(s.MaSach)     AS TongSoSach,
    SUM(s.SoLuong)      AS TongSoLuong,
    SUM(s.SoLuongConLai) AS SoLuongConLai,
    SUM(s.SoLuong - s.SoLuongConLai) AS DangMuon
FROM THE_LOAI tl
LEFT JOIN SACH s ON s.MaTheLoai = tl.MaTheLoai
GROUP BY tl.MaTheLoai, tl.TenTheLoai;
GO

-- ============================================================
-- 7. DỮ LIỆU MẪU
-- ============================================================
INSERT INTO THE_LOAI (TenTheLoai, MoTa) VALUES
(N'Văn học',        N'Tiểu thuyết, truyện ngắn, thơ ca'),
(N'Kỹ thuật - Công nghệ', N'Lập trình, điện tử, cơ khí'),
(N'Kinh tế',        N'Quản trị kinh doanh, tài chính, marketing'),
(N'Khoa học',       N'Vật lý, hóa học, sinh học'),
(N'Lịch sử - Địa lý', N'Lịch sử thế giới, địa lý');

INSERT INTO SACH (TenSach, TacGia, NhaXuatBan, NamXuatBan, MaTheLoai, SoLuong, SoLuongConLai, GiaTri) VALUES
(N'Dế Mèn Phiêu Lưu Ký',   N'Tô Hoài',         N'NXB Kim Đồng',    1941, 1, 5, 5, 65000),
(N'Số Đỏ',                  N'Vũ Trọng Phụng',  N'NXB Văn Học',     1936, 1, 3, 3, 75000),
(N'Clean Code',             N'Robert C. Martin', N'Prentice Hall',   2008, 2, 4, 4, 350000),
(N'Lập trình Python cơ bản',N'Nguyễn Văn A',    N'NXB Thông Tin',   2022, 2, 6, 6, 120000),
(N'Đắc Nhân Tâm',           N'Dale Carnegie',   N'NXB Tổng Hợp',    1936, 3, 8, 8, 85000);

INSERT INTO NHAN_VIEN (HoTen, ChucVu, TaiKhoan, MatKhau) VALUES
(N'Trần Thị Hoa',   N'Quản lý',  'hoa.tran',  'hash_matkhau_1'),
(N'Nguyễn Văn Bình',N'Thủ thư',  'binh.nv',   'hash_matkhau_2');

INSERT INTO THANH_VIEN (HoTen, Email, SoDienThoai, NgayHetHan) VALUES
(N'Lê Minh Tuấn',   'tuan.le@email.com',   '0901234567', '2026-12-31'),
(N'Phạm Thu Hằng',  'hang.pt@email.com',   '0912345678', '2026-06-30'),
(N'Hoàng Đức Anh',  'anh.hd@email.com',    '0923456789', '2027-01-15');

-- Tạo phiếu mượn thử
EXEC sp_MuonSach @MaTV = 1, @MaSach = 3, @MaNV = 2, @SoNgayMuon = 14;
EXEC sp_MuonSach @MaTV = 2, @MaSach = 5, @MaNV = 2, @SoNgayMuon = 7;
GO

-- ============================================================
-- 8. TRUY VẤN KIỂM TRA
-- ============================================================

-- Xem tất cả phiếu đang mượn
SELECT * FROM vw_DangMuon;

-- Thống kê sách theo thể loại
SELECT * FROM vw_ThongKeSach;

-- Tìm sách còn có sẵn
SELECT MaSach, TenSach, TacGia, SoLuongConLai
FROM SACH WHERE SoLuongConLai > 0
ORDER BY TenSach;

-- Thực hiện trả sách
-- EXEC sp_TraSach @MaMuon = 1;
GO