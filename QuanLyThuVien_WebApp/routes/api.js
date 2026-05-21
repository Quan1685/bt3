const express = require('express');
const router = express.Router();
const { sql, poolPromise } = require('../db');

// --- Dashboard Stats ---
router.get('/stats', async (req, res) => {
    try {
        const pool = await poolPromise;
        const resultSach = await pool.request().query('SELECT COUNT(*) as count FROM SACH');
        const resultThanhVien = await pool.request().query('SELECT COUNT(*) as count FROM THANH_VIEN');
        const resultMuon = await pool.request().query("SELECT COUNT(*) as count FROM MUON_SACH WHERE TrangThai IN (N'Đang mượn', N'Quá hạn')");
        
        res.json({
            sach: resultSach.recordset[0].count,
            thanhvien: resultThanhVien.recordset[0].count,
            dangmuon: resultMuon.recordset[0].count
        });
    } catch (err) {
        res.status(500).send(err.message);
    }
});

// Dashboard: Sach sap/qua han tra
router.get('/dashboard/quahan', async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query(`
            SELECT TOP 8 tv.HoTen as TenThanhVien, s.TenSach, m.NgayHenTra, m.TrangThai
            FROM MUON_SACH m
            JOIN THANH_VIEN tv ON m.MaTV = tv.MaTV
            JOIN SACH s ON m.MaSach = s.MaSach
            WHERE m.TrangThai IN (N'Đang mượn', N'Quá hạn')
              AND m.NgayHenTra <= DATEADD(DAY, 3, CAST(GETDATE() AS DATE))
            ORDER BY m.NgayHenTra ASC
        `);
        res.json(result.recordset);
    } catch (err) { res.status(500).send(err.message); }
});

// Dashboard: Sach con it nhat
router.get('/dashboard/sachit', async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query(`
            SELECT TOP 8 TenSach, TacGia, SoLuong, SoLuongConLai
            FROM SACH
            ORDER BY SoLuongConLai ASC, TenSach ASC
        `);
        res.json(result.recordset);
    } catch (err) { res.status(500).send(err.message); }
});

// --- CRUD Sách ---
router.get('/sach', async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query(`
            SELECT s.MaSach, s.TenSach, s.TacGia, s.NhaXuatBan, s.NamXuatBan, s.SoLuong, s.SoLuongConLai, t.TenTheLoai, s.GiaTri, s.MaTheLoai
            FROM SACH s
            JOIN THE_LOAI t ON s.MaTheLoai = t.MaTheLoai
            ORDER BY s.MaSach DESC
        `);
        res.json(result.recordset);
    } catch (err) {
        res.status(500).send(err.message);
    }
});

router.post('/sach', async (req, res) => {
    try {
        const { TenSach, TacGia, NhaXuatBan, NamXuatBan, MaTheLoai, SoLuong, GiaTri } = req.body;
        const pool = await poolPromise;
        await pool.request()
            .input('TenSach', sql.NVarChar, TenSach)
            .input('TacGia', sql.NVarChar, TacGia)
            .input('NhaXuatBan', sql.NVarChar, NhaXuatBan)
            .input('NamXuatBan', sql.Int, NamXuatBan || null)
            .input('MaTheLoai', sql.Int, MaTheLoai)
            .input('SoLuong', sql.Int, SoLuong)
            .input('GiaTri', sql.Decimal, GiaTri || null)
            .query(`
                INSERT INTO SACH (TenSach, TacGia, NhaXuatBan, NamXuatBan, MaTheLoai, SoLuong, SoLuongConLai, GiaTri)
                VALUES (@TenSach, @TacGia, @NhaXuatBan, @NamXuatBan, @MaTheLoai, @SoLuong, @SoLuong, @GiaTri)
            `);
        res.json({ success: true, message: 'Thêm sách thành công' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.put('/sach/:id', async (req, res) => {
    try {
        const { TenSach, TacGia, NhaXuatBan, NamXuatBan, MaTheLoai, SoLuong, GiaTri } = req.body;
        const pool = await poolPromise;
        
        const oldSach = await pool.request().input('MaSach', sql.Int, req.params.id).query('SELECT SoLuong, SoLuongConLai FROM SACH WHERE MaSach = @MaSach');
        if (oldSach.recordset.length === 0) return res.status(404).send('Not found');
        
        const diff = SoLuong - oldSach.recordset[0].SoLuong;
        
        await pool.request()
            .input('MaSach', sql.Int, req.params.id)
            .input('TenSach', sql.NVarChar, TenSach)
            .input('TacGia', sql.NVarChar, TacGia)
            .input('NhaXuatBan', sql.NVarChar, NhaXuatBan)
            .input('NamXuatBan', sql.Int, NamXuatBan || null)
            .input('MaTheLoai', sql.Int, MaTheLoai)
            .input('SoLuong', sql.Int, SoLuong)
            .input('Diff', sql.Int, diff)
            .input('GiaTri', sql.Decimal, GiaTri || null)
            .query(`
                UPDATE SACH
                SET TenSach = @TenSach, TacGia = @TacGia, NhaXuatBan = @NhaXuatBan, NamXuatBan = @NamXuatBan, 
                    MaTheLoai = @MaTheLoai, SoLuong = @SoLuong, SoLuongConLai = SoLuongConLai + @Diff, GiaTri = @GiaTri
                WHERE MaSach = @MaSach
            `);
        res.json({ success: true, message: 'Sửa sách thành công' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.delete('/sach/:id', async (req, res) => {
    try {
        const pool = await poolPromise;
        await pool.request()
            .input('MaSach', sql.Int, req.params.id)
            .query('DELETE FROM SACH WHERE MaSach = @MaSach');
        res.json({ success: true, message: 'Xóa sách thành công' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

// GET The Loai
router.get('/theloai', async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query('SELECT * FROM THE_LOAI');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).send(err.message);
    }
});

// --- CRUD Thành Viên ---
router.get('/thanhvien', async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query(`
            SELECT MaTV, HoTen, Email, SoDienThoai, DiaChi, NgayDangKy, NgayHetHan, TrangThai
            FROM THANH_VIEN
            ORDER BY MaTV DESC
        `);
        res.json(result.recordset);
    } catch (err) {
        res.status(500).send(err.message);
    }
});

router.post('/thanhvien', async (req, res) => {
    try {
        const { HoTen, Email, SoDienThoai, DiaChi, NgayDangKy, NgayHetHan, TrangThai } = req.body;
        const pool = await poolPromise;
        await pool.request()
            .input('HoTen', sql.NVarChar, HoTen)
            .input('Email', sql.VarChar, Email)
            .input('SoDienThoai', sql.VarChar, SoDienThoai)
            .input('DiaChi', sql.NVarChar, DiaChi)
            .input('NgayDangKy', sql.Date, NgayDangKy || new Date())
            .input('NgayHetHan', sql.Date, NgayHetHan)
            .input('TrangThai', sql.NVarChar, TrangThai || 'Hoạt động')
            .query(`
                INSERT INTO THANH_VIEN (HoTen, Email, SoDienThoai, DiaChi, NgayDangKy, NgayHetHan, TrangThai)
                VALUES (@HoTen, @Email, @SoDienThoai, @DiaChi, @NgayDangKy, @NgayHetHan, @TrangThai)
            `);
        res.json({ success: true, message: 'Thêm thành viên thành công' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.put('/thanhvien/:id', async (req, res) => {
    try {
        const { HoTen, Email, SoDienThoai, DiaChi, NgayDangKy, NgayHetHan, TrangThai } = req.body;
        const pool = await poolPromise;
        await pool.request()
            .input('MaTV', sql.Int, req.params.id)
            .input('HoTen', sql.NVarChar, HoTen)
            .input('Email', sql.VarChar, Email)
            .input('SoDienThoai', sql.VarChar, SoDienThoai)
            .input('DiaChi', sql.NVarChar, DiaChi)
            .input('NgayDangKy', sql.Date, NgayDangKy)
            .input('NgayHetHan', sql.Date, NgayHetHan)
            .input('TrangThai', sql.NVarChar, TrangThai)
            .query(`
                UPDATE THANH_VIEN
                SET HoTen = @HoTen, Email = @Email, SoDienThoai = @SoDienThoai, DiaChi = @DiaChi,
                    NgayDangKy = @NgayDangKy, NgayHetHan = @NgayHetHan, TrangThai = @TrangThai
                WHERE MaTV = @MaTV
            `);
        res.json({ success: true, message: 'Cập nhật thành viên thành công' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.delete('/thanhvien/:id', async (req, res) => {
    try {
        const pool = await poolPromise;
        await pool.request()
            .input('MaTV', sql.Int, req.params.id)
            .query('DELETE FROM THANH_VIEN WHERE MaTV = @MaTV');
        res.json({ success: true, message: 'Xóa thành viên thành công' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

// --- Login ---
router.post('/login', async (req, res) => {
    try {
        const { TaiKhoan, MatKhau } = req.body;
        const pool = await poolPromise;
        const result = await pool.request()
            .input('TaiKhoan', sql.VarChar, TaiKhoan)
            .input('MatKhau', sql.VarChar, MatKhau)
            .query('SELECT MaNV, HoTen, ChucVu FROM NHAN_VIEN WHERE TaiKhoan = @TaiKhoan AND MatKhau = @MatKhau');
            
        if (result.recordset.length > 0) {
            res.json({ success: true, user: result.recordset[0] });
        } else {
            res.json({ success: false, message: 'Sai tài khoản hoặc mật khẩu' });
        }
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

// --- Mượn/Trả Sách ---
router.get('/muonsach', async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query(`
            SELECT m.MaMuon, m.MaTV, m.MaSach, tv.HoTen as TenThanhVien, s.TenSach, 
                   m.NgayMuon, m.NgayHenTra, m.NgayTraThuc, m.TrangThai, m.GhiChu
            FROM MUON_SACH m
            JOIN THANH_VIEN tv ON m.MaTV = tv.MaTV
            JOIN SACH s ON m.MaSach = s.MaSach
            ORDER BY m.MaMuon DESC
        `);
        res.json(result.recordset);
    } catch (err) {
        res.status(500).send(err.message);
    }
});

router.post('/muonsach', async (req, res) => {
    try {
        const { MaTV, MaSach, MaNV, NgayMuon, NgayHenTra } = req.body;
        const pool = await poolPromise;
        
        // Validate thanh vien
        const tvCheck = await pool.request().input('MaTV', sql.Int, MaTV)
            .query("SELECT 1 FROM THANH_VIEN WHERE MaTV = @MaTV AND TrangThai = N'Hoạt động' AND NgayHetHan >= CAST(GETDATE() AS DATE)");
        if(tvCheck.recordset.length === 0)
            return res.status(400).json({ success: false, message: 'Thành viên không hợp lệ hoặc đã hết hạn.' });
        
        // Validate sach con hang
        const sachCheck = await pool.request().input('MaSach', sql.Int, MaSach)
            .query('SELECT 1 FROM SACH WHERE MaSach = @MaSach AND SoLuongConLai > 0');
        if(sachCheck.recordset.length === 0)
            return res.status(400).json({ success: false, message: 'Sách hiện không có sẵn để mượn.' });
        
        // Direct INSERT (trigger trg_MuonSach_Insert will update SoLuongConLai)
        await pool.request()
            .input('MaTV', sql.Int, MaTV)
            .input('MaSach', sql.Int, MaSach)
            .input('MaNV', sql.Int, MaNV)
            .input('NgayMuon', sql.Date, NgayMuon)
            .input('NgayHenTra', sql.Date, NgayHenTra)
            .query(`
                INSERT INTO MUON_SACH (MaTV, MaSach, MaNV_Duyet, NgayMuon, NgayHenTra)
                VALUES (@MaTV, @MaSach, @MaNV, @NgayMuon, @NgayHenTra)
            `);
        res.json({ success: true, message: 'Tạo phiếu mượn thành công' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.post('/trasach/:id', async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request()
            .input('MaMuon', sql.Int, req.params.id)
            .execute('sp_TraSach');
        res.json({ success: true, data: result.recordsets[0][0] }); // sp returns info
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

// --- Phạt ---
router.get('/phat', async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query(`
            SELECT p.MaPhat, p.MaMuon, tv.HoTen as TenThanhVien, s.TenSach, 
                   p.SoTienPhat, p.LyDo, p.NgayLap, p.TrangThaiThanhToan, p.NgayThanhToan
            FROM PHAT p
            JOIN MUON_SACH m ON p.MaMuon = m.MaMuon
            JOIN THANH_VIEN tv ON m.MaTV = tv.MaTV
            JOIN SACH s ON m.MaSach = s.MaSach
            ORDER BY p.MaPhat DESC
        `);
        res.json(result.recordset);
    } catch (err) {
        res.status(500).send(err.message);
    }
});

router.put('/phat/:id/thanhtoan', async (req, res) => {
    try {
        const pool = await poolPromise;
        await pool.request()
            .input('MaPhat', sql.Int, req.params.id)
            .query(`
                UPDATE PHAT 
                SET TrangThaiThanhToan = N'Đã thanh toán', NgayThanhToan = GETDATE()
                WHERE MaPhat = @MaPhat
            `);
        res.json({ success: true, message: 'Thanh toán thành công' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

// --- CRUD Nhân Viên ---
router.get('/nhanvien', async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query(`
            SELECT MaNV, HoTen, ChucVu, TaiKhoan, NgayTao
            FROM NHAN_VIEN
            ORDER BY MaNV DESC
        `);
        res.json(result.recordset);
    } catch (err) {
        res.status(500).send(err.message);
    }
});

router.post('/nhanvien', async (req, res) => {
    try {
        const { HoTen, ChucVu, TaiKhoan, MatKhau } = req.body;
        const pool = await poolPromise;
        await pool.request()
            .input('HoTen', sql.NVarChar, HoTen)
            .input('ChucVu', sql.NVarChar, ChucVu || 'Thủ thư')
            .input('TaiKhoan', sql.VarChar, TaiKhoan)
            .input('MatKhau', sql.VarChar, MatKhau)
            .query(`
                INSERT INTO NHAN_VIEN (HoTen, ChucVu, TaiKhoan, MatKhau)
                VALUES (@HoTen, @ChucVu, @TaiKhoan, @MatKhau)
            `);
        res.json({ success: true, message: 'Thêm nhân viên thành công' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.put('/nhanvien/:id', async (req, res) => {
    try {
        const { HoTen, ChucVu, TaiKhoan, MatKhau } = req.body;
        const pool = await poolPromise;
        // Only update password if provided
        if (MatKhau) {
            await pool.request()
                .input('MaNV', sql.Int, req.params.id)
                .input('HoTen', sql.NVarChar, HoTen)
                .input('ChucVu', sql.NVarChar, ChucVu)
                .input('TaiKhoan', sql.VarChar, TaiKhoan)
                .input('MatKhau', sql.VarChar, MatKhau)
                .query(`
                    UPDATE NHAN_VIEN
                    SET HoTen = @HoTen, ChucVu = @ChucVu, TaiKhoan = @TaiKhoan, MatKhau = @MatKhau
                    WHERE MaNV = @MaNV
                `);
        } else {
            await pool.request()
                .input('MaNV', sql.Int, req.params.id)
                .input('HoTen', sql.NVarChar, HoTen)
                .input('ChucVu', sql.NVarChar, ChucVu)
                .input('TaiKhoan', sql.VarChar, TaiKhoan)
                .query(`
                    UPDATE NHAN_VIEN
                    SET HoTen = @HoTen, ChucVu = @ChucVu, TaiKhoan = @TaiKhoan
                    WHERE MaNV = @MaNV
                `);
        }
        res.json({ success: true, message: 'Cập nhật nhân viên thành công' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

router.delete('/nhanvien/:id', async (req, res) => {
    try {
        const pool = await poolPromise;
        await pool.request()
            .input('MaNV', sql.Int, req.params.id)
            .query('DELETE FROM NHAN_VIEN WHERE MaNV = @MaNV');
        res.json({ success: true, message: 'Xóa nhân viên thành công' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

module.exports = router;

