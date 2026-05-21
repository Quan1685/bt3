// Utility functions
const API_URL = '/api';

function openModal(id) {
    document.getElementById(id).classList.add('show');
}

function closeModal(id) {
    document.getElementById(id).classList.remove('show');
}

// Format currency
function formatCurrency(amount) {
    if (!amount) return '0 ₫';
    return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(amount);
}

// ---------------- DASHBOARD ----------------
async function loadDashboardStats() {
    if(!document.getElementById('stat-sach')) return;
    
    try {
        const res = await fetch(`${API_URL}/stats`);
        const data = await res.json();
        
        document.getElementById('stat-sach').innerText = data.sach;
        document.getElementById('stat-thanhvien').innerText = data.thanhvien;
        document.getElementById('stat-dangmuon').innerText = data.dangmuon;
    } catch (err) {
        console.error('Lỗi khi tải thống kê:', err);
    }

    // Load widgets
    loadDashQuaHan();
    loadDashSachIt();
}

async function loadDashQuaHan() {
    const tbody = document.getElementById('dash-quahan-body');
    if(!tbody) return;
    try {
        const res = await fetch(`${API_URL}/dashboard/quahan`);
        const data = await res.json();
        if(data.length === 0) {
            tbody.innerHTML = '<tr><td colspan="4" style="text-align:center;color:var(--success)"><i class="fa-solid fa-circle-check"></i> Không có sách sắp / quá hạn!</td></tr>';
            return;
        }
        tbody.innerHTML = data.map(m => {
            const isOver = m.TrangThai === 'Quá hạn';
            const rowStyle = isOver ? 'background: rgba(239,68,68,0.06)' : '';
            return `<tr style="${rowStyle}">
                <td style="font-weight:500">${m.TenThanhVien}</td>
                <td>${m.TenSach}</td>
                <td>${m.NgayHenTra.split('T')[0]}</td>
                <td><span class="status ${isOver ? 'danger' : 'active'}">${m.TrangThai}</span></td>
            </tr>`;
        }).join('');
    } catch(err) {
        tbody.innerHTML = '<tr><td colspan="4" style="text-align:center;color:var(--text-muted)">Không tải được dữ liệu</td></tr>';
    }
}

async function loadDashSachIt() {
    const tbody = document.getElementById('dash-sachit-body');
    if(!tbody) return;
    try {
        const res = await fetch(`${API_URL}/dashboard/sachit`);
        const data = await res.json();
        tbody.innerHTML = data.map(s => {
            const color = s.SoLuongConLai === 0 ? 'var(--danger)' : (s.SoLuongConLai <= 1 ? '#f59e0b' : 'var(--success)');
            return `<tr>
                <td style="font-weight:500">${s.TenSach}</td>
                <td>${s.TacGia}</td>
                <td>${s.SoLuong}</td>
                <td><span style="color:${color};font-weight:bold">${s.SoLuongConLai}</span></td>
            </tr>`;
        }).join('');
    } catch(err) {
        tbody.innerHTML = '<tr><td colspan="4" style="text-align:center;color:var(--text-muted)">Không tải được dữ liệu</td></tr>';
    }
}

// ---------------- SÁCH ----------------
let currentSachList = [];

function renderSachTable(list) {
    const tbody = document.getElementById('sach-table-body');
    if(!tbody) return;
    tbody.innerHTML = '';
    list.forEach(sach => {
        tbody.innerHTML += `
            <tr>
                <td>#${sach.MaSach}</td>
                <td style="font-weight: 500">${sach.TenSach}</td>
                <td>${sach.TacGia}</td>
                <td>${sach.NhaXuatBan || ''}</td>
                <td>${sach.NamXuatBan || ''}</td>
                <td><span class="status active">${sach.TenTheLoai}</span></td>
                <td>${sach.SoLuong}</td>
                <td><span style="color: ${sach.SoLuongConLai > 0 ? 'var(--success)' : 'var(--danger)'}; font-weight: bold">${sach.SoLuongConLai}</span></td>
                <td>
                    <button class="btn btn-sm btn-primary" onclick="editSach(${sach.MaSach})"><i class="fa-solid fa-pen"></i></button>
                    <button class="btn btn-sm btn-danger" onclick="deleteSach(${sach.MaSach})"><i class="fa-solid fa-trash"></i></button>
                </td>
            </tr>
        `;
    });
}

async function loadSach() {
    if(!document.getElementById('sach-table-body')) return;
    try {
        const res = await fetch(`${API_URL}/sach`);
        currentSachList = await res.json();
        renderSachTable(currentSachList);
        const inp = document.getElementById('searchSachTable');
        if(inp) {
            inp.oninput = () => {
                const q = inp.value.toLowerCase();
                renderSachTable(currentSachList.filter(s =>
                    (s.TenSach||'').toLowerCase().includes(q) ||
                    (s.TacGia||'').toLowerCase().includes(q) ||
                    (s.NhaXuatBan||'').toLowerCase().includes(q) ||
                    (s.TenTheLoai||'').toLowerCase().includes(q)
                ));
            };
        }
    } catch (err) { console.error('Lỗi tải danh sách Sách:', err); }
}

async function loadTheLoai() {
    const select = document.getElementById('theLoai');
    if(!select) return;

    try {
        const res = await fetch(`${API_URL}/theloai`);
        const theloais = await res.json();
        select.innerHTML = '';
        theloais.forEach(tl => {
            select.innerHTML += `<option value="${tl.MaTheLoai}">${tl.TenTheLoai}</option>`;
        });
    } catch(err) {
        console.error('Lỗi tải thể loại:', err);
    }
}

function openSachModal() {
    document.getElementById('modalTitle').innerText = 'Thêm Sách Mới';
    document.getElementById('sachForm').reset();
    document.getElementById('sachId').value = '';
    openModal('sachModal');
}

function editSach(id) {
    const sach = currentSachList.find(s => s.MaSach === id);
    if(sach) {
        document.getElementById('modalTitle').innerText = 'Sửa Sách';
        document.getElementById('sachId').value = sach.MaSach;
        document.getElementById('tenSach').value = sach.TenSach;
        document.getElementById('tacGia').value = sach.TacGia;
        document.getElementById('nhaXuatBan').value = sach.NhaXuatBan || '';
        document.getElementById('namXuatBan').value = sach.NamXuatBan || '';
        document.getElementById('theLoai').value = sach.MaTheLoai;
        document.getElementById('soLuong').value = sach.SoLuong;
        document.getElementById('giaTri').value = sach.GiaTri || '';
        openModal('sachModal');
    }
}

async function deleteSach(id) {
    if(confirm('Bạn có chắc chắn muốn xóa cuốn sách này?')) {
        try {
            await fetch(`${API_URL}/sach/${id}`, { method: 'DELETE' });
            loadSach();
        } catch(err) {
            console.error(err);
        }
    }
}

const sachForm = document.getElementById('sachForm');
if(sachForm) {
    sachForm.addEventListener('submit', async (e) => {
        e.preventDefault();
        
        const id = document.getElementById('sachId').value;
        const data = {
            TenSach: document.getElementById('tenSach').value,
            TacGia: document.getElementById('tacGia').value,
            NhaXuatBan: document.getElementById('nhaXuatBan').value,
            NamXuatBan: document.getElementById('namXuatBan').value ? parseInt(document.getElementById('namXuatBan').value) : null,
            MaTheLoai: document.getElementById('theLoai').value,
            SoLuong: document.getElementById('soLuong').value,
            GiaTri: document.getElementById('giaTri').value || null
        };

        const method = id ? 'PUT' : 'POST';
        const url = id ? `${API_URL}/sach/${id}` : `${API_URL}/sach`;

        try {
            const res = await fetch(url, {
                method: method,
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(data)
            });
            const result = await res.json();
            if(result.success) {
                closeModal('sachModal');
                loadSach();
            } else {
                alert('Lỗi: ' + result.message);
            }
        } catch(err) {
            console.error(err);
        }
    });
}

// ---------------- THÀNH VIÊN ----------------
let currentTvList = [];

function renderTVTable(list) {
    const tbody = document.getElementById('tv-table-body');
    if(!tbody) return;
    tbody.innerHTML = '';
    list.forEach(tv => {
        const statusClass = tv.TrangThai === 'Hoạt động' ? 'active' : 'inactive';
        tbody.innerHTML += `
            <tr>
                <td>#${tv.MaTV}</td>
                <td style="font-weight: 500">${tv.HoTen}</td>
                <td>${tv.Email}</td>
                <td>${tv.SoDienThoai || ''}</td>
                <td><span class="status ${statusClass}">${tv.TrangThai}</span></td>
                <td>
                    <button class="btn btn-sm btn-primary" onclick="editTv(${tv.MaTV})"><i class="fa-solid fa-pen"></i></button>
                    <button class="btn btn-sm btn-danger" onclick="deleteTv(${tv.MaTV})"><i class="fa-solid fa-trash"></i></button>
                </td>
            </tr>
        `;
    });
}

async function loadThanhVien() {
    if(!document.getElementById('tv-table-body')) return;
    try {
        const res = await fetch(`${API_URL}/thanhvien`);
        currentTvList = await res.json();
        renderTVTable(currentTvList);
        const inp = document.getElementById('searchTVTable');
        if(inp) {
            inp.oninput = () => {
                const q = inp.value.toLowerCase();
                renderTVTable(currentTvList.filter(t =>
                    (t.HoTen||'').toLowerCase().includes(q) ||
                    (t.Email||'').toLowerCase().includes(q) ||
                    (t.SoDienThoai||'').toLowerCase().includes(q) ||
                    (t.TrangThai||'').toLowerCase().includes(q)
                ));
            };
        }
    } catch (err) { console.error('Lỗi tải danh sách TV:', err); }
}

function openThanhVienModal() {
    document.getElementById('modalTitleTV').innerText = 'Thêm Thành Viên';
    document.getElementById('tvForm').reset();
    document.getElementById('tvId').value = '';
    
    const today = new Date();
    document.getElementById('ngayDangKy').value = today.toISOString().split('T')[0];
    const nextMonth = new Date(today);
    nextMonth.setMonth(today.getMonth() + 1);
    document.getElementById('ngayHetHan').value = nextMonth.toISOString().split('T')[0];
    
    openModal('tvModal');
}

function editTv(id) {
    const tv = currentTvList.find(t => t.MaTV === id);
    if(tv) {
        document.getElementById('modalTitleTV').innerText = 'Sửa Thành Viên';
        document.getElementById('tvId').value = tv.MaTV;
        document.getElementById('hoTen').value = tv.HoTen;
        document.getElementById('email').value = tv.Email;
        document.getElementById('sdt').value = tv.SoDienThoai || '';
        document.getElementById('diaChi').value = tv.DiaChi || '';
        document.getElementById('ngayDangKy').value = tv.NgayDangKy ? tv.NgayDangKy.split('T')[0] : '';
        document.getElementById('ngayHetHan').value = tv.NgayHetHan ? tv.NgayHetHan.split('T')[0] : '';
        document.getElementById('trangThai').value = tv.TrangThai;
        openModal('tvModal');
    }
}

async function deleteTv(id) {
    if(confirm('Bạn có chắc chắn muốn xóa thành viên này?')) {
        try {
            await fetch(`${API_URL}/thanhvien/${id}`, { method: 'DELETE' });
            loadThanhVien();
        } catch(err) {
            console.error(err);
        }
    }
}

const tvForm = document.getElementById('tvForm');
if(tvForm) {
    tvForm.addEventListener('submit', async (e) => {
        e.preventDefault();
        
        const id = document.getElementById('tvId').value;
        const data = {
            HoTen: document.getElementById('hoTen').value,
            Email: document.getElementById('email').value,
            SoDienThoai: document.getElementById('sdt').value,
            DiaChi: document.getElementById('diaChi').value,
            NgayDangKy: document.getElementById('ngayDangKy').value,
            NgayHetHan: document.getElementById('ngayHetHan').value,
            TrangThai: document.getElementById('trangThai').value
        };

        const method = id ? 'PUT' : 'POST';
        const url = id ? `${API_URL}/thanhvien/${id}` : `${API_URL}/thanhvien`;

        try {
            const res = await fetch(url, {
                method: method,
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(data)
            });
            const result = await res.json();
            if(result.success) {
                closeModal('tvModal');
                loadThanhVien();
            } else {
                alert('Lỗi: ' + result.message);
            }
        } catch(err) {
            console.error(err);
        }
    });
}

// ---------------- AUTHENTICATION ----------------
function checkAuth(requireAdmin = false) {
    const userStr = localStorage.getItem('user');
    if (!userStr && !window.location.pathname.includes('login.html')) {
        window.location.href = '/login.html';
        return;
    }
    
    if (userStr) {
        const user = JSON.parse(userStr);
        
        // Display user info
        if (document.getElementById('userInfo')) {
            document.getElementById('userInfo').innerHTML = `<i class="fa-solid fa-user-circle"></i> Xin chào, ${user.HoTen} (${user.ChucVu})`;
        }
        
        // Show Nhan Vien menu only for Quan ly
        const menuNv = document.getElementById('menu-nhanvien');
        if (menuNv && user.ChucVu === 'Quản lý') {
            menuNv.style.display = 'block';
        }
        
        // Kick non-admin from admin-only pages
        if (requireAdmin && user.ChucVu !== 'Quản lý') {
            alert('Bạn không có quyền truy cập trang này!');
            window.location.href = '/';
        }
    }
}

function logout() {
    localStorage.removeItem('user');
    window.location.href = '/login.html';
}

// ---------------- MƯỢN TRẢ ----------------
let currentMuonList = [];

function renderMuonTable(list) {
    const tbody = document.getElementById('muontra-table-body');
    if(!tbody) return;
    tbody.innerHTML = '';
    list.forEach(m => {
        const statusClass = m.TrangThai === 'Đang mượn' ? 'active' : (m.TrangThai === 'Đã trả' ? 'success' : 'danger');
        let actionBtn = m.TrangThai === 'Đang mượn' || m.TrangThai === 'Quá hạn'
            ? `<button class="btn btn-sm btn-primary" onclick="traSach(${m.MaMuon})">Trả Sách</button>`
            : '';
        tbody.innerHTML += `
            <tr>
                <td>#${m.MaMuon}</td>
                <td style="font-weight: 500">${m.TenThanhVien}</td>
                <td>${m.TenSach}</td>
                <td>${m.NgayMuon.split('T')[0]}</td>
                <td>${m.NgayHenTra.split('T')[0]}</td>
                <td>${m.NgayTraThuc ? m.NgayTraThuc.split('T')[0] : '-'}</td>
                <td><span class="status ${statusClass}">${m.TrangThai}</span></td>
                <td>${actionBtn}</td>
            </tr>
        `;
    });
}

async function loadMuonTra() {
    if(!document.getElementById('muontra-table-body')) return;
    try {
        const res = await fetch(`${API_URL}/muonsach`);
        currentMuonList = await res.json();
        renderMuonTable(currentMuonList);
        const inp = document.getElementById('searchMuonTable');
        if(inp) {
            inp.oninput = () => {
                const q = inp.value.toLowerCase();
                renderMuonTable(currentMuonList.filter(m =>
                    (m.TenThanhVien||'').toLowerCase().includes(q) ||
                    (m.TenSach||'').toLowerCase().includes(q) ||
                    (m.TrangThai||'').toLowerCase().includes(q)
                ));
            };
        }
    } catch(err) { console.error(err); }
}

// Store full data for filtering
let allTVData = [];
let allSachData = [];

async function loadSelectData() {
    if(!document.getElementById('muonThanhVien')) return;
    try {
        let res = await fetch(`${API_URL}/thanhvien`);
        allTVData = (await res.json()).filter(t => t.TrangThai === 'Hoạt động');
        
        res = await fetch(`${API_URL}/sach`);
        allSachData = (await res.json()).filter(s => s.SoLuongConLai > 0);
        
        renderTVOptions(allTVData);
        renderSachOptions(allSachData);
    } catch(err) { console.error(err); }
}

function renderTVOptions(list) {
    const sel = document.getElementById('muonThanhVien');
    if(!sel) return;
    sel.innerHTML = list.map(t => `<option value="${t.MaTV}">${t.HoTen}</option>`).join('');
}

function renderSachOptions(list) {
    const sel = document.getElementById('muonSach');
    if(!sel) return;
    sel.innerHTML = list.map(s => `<option value="${s.MaSach}">${s.TenSach} (Còn: ${s.SoLuongConLai})</option>`).join('');
}

// Attach search listeners
document.addEventListener('DOMContentLoaded', () => {
    const searchTV = document.getElementById('searchTV');
    const tvSelect = document.getElementById('muonThanhVien');
    if(searchTV) searchTV.addEventListener('input', () => {
        const q = searchTV.value.toLowerCase();
        renderTVOptions(allTVData.filter(t => t.HoTen.toLowerCase().includes(q)));
    });
    if(tvSelect) tvSelect.addEventListener('change', () => {
        const selected = tvSelect.options[tvSelect.selectedIndex];
        if(selected && document.getElementById('searchTV'))
            document.getElementById('searchTV').value = selected.text;
    });
    
    const searchSach = document.getElementById('searchSach');
    const sachSelect = document.getElementById('muonSach');
    if(searchSach) searchSach.addEventListener('input', () => {
        const q = searchSach.value.toLowerCase();
        renderSachOptions(allSachData.filter(s => s.TenSach.toLowerCase().includes(q)));
    });
    if(sachSelect) sachSelect.addEventListener('change', () => {
        const selected = sachSelect.options[sachSelect.selectedIndex];
        if(selected && document.getElementById('searchSach'))
            document.getElementById('searchSach').value = selected.text;
    });
});

function openMuonModal() {
    document.getElementById('muonForm').reset();
    const today = new Date();
    const todayStr = today.toISOString().split('T')[0];
    document.getElementById('muonNgayMuon').value = todayStr;
    // Default return date: 14 days from today
    const defaultDate = new Date(today);
    defaultDate.setDate(defaultDate.getDate() + 14);
    document.getElementById('muonNgayHenTra').value = defaultDate.toISOString().split('T')[0];
    // Reset search and re-render all options
    if(document.getElementById('searchTV')) document.getElementById('searchTV').value = '';
    if(document.getElementById('searchSach')) document.getElementById('searchSach').value = '';
    renderTVOptions(allTVData);
    renderSachOptions(allSachData);
    openModal('muonModal');
}

const muonForm = document.getElementById('muonForm');
if(muonForm) {
    muonForm.addEventListener('submit', async (e) => {
        e.preventDefault();
        const user = JSON.parse(localStorage.getItem('user'));
        const ngayMuon = document.getElementById('muonNgayMuon').value;
        const ngayHenTra = document.getElementById('muonNgayHenTra').value;
        if(ngayHenTra <= ngayMuon) { alert('Ngày hẹn trả phải sau ngày mượn!'); return; }
        const data = {
            MaTV: document.getElementById('muonThanhVien').value,
            MaSach: document.getElementById('muonSach').value,
            MaNV: user.MaNV,
            NgayMuon: ngayMuon,
            NgayHenTra: ngayHenTra
        };
        try {
            const res = await fetch(`${API_URL}/muonsach`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(data)
            });
            const result = await res.json();
            if(result.success) {
                closeModal('muonModal');
                loadMuonTra();
            } else { alert('Lỗi: ' + result.message); }
        } catch(err) { console.error(err); }
    });
}

async function traSach(id) {
    if(confirm('Xác nhận trả cuốn sách này?')) {
        try {
            const res = await fetch(`${API_URL}/trasach/${id}`, { method: 'POST' });
            const result = await res.json();
            if(result.success) {
                alert(result.data.ThongBao + (result.data.TienPhat > 0 ? `\nPhạt: ${formatCurrency(result.data.TienPhat)}` : ''));
                loadMuonTra();
            } else { alert('Lỗi: ' + result.message); }
        } catch(err) { console.error(err); }
    }
}

// ---------------- PHẠT ----------------
let currentPhatList = [];

function renderPhatTable(list) {
    const tbody = document.getElementById('phat-table-body');
    if(!tbody) return;
    tbody.innerHTML = '';
    list.forEach(p => {
        const statusClass = p.TrangThaiThanhToan === 'Đã thanh toán' ? 'success' : 'danger';
        let actionBtn = p.TrangThaiThanhToan === 'Chưa thanh toán'
            ? `<button class="btn btn-sm btn-primary" onclick="thanhToanPhat(${p.MaPhat})">Thu Tiền</button>`
            : '';
        tbody.innerHTML += `
            <tr>
                <td>#${p.MaPhat}</td>
                <td>#${p.MaMuon}</td>
                <td style="font-weight: 500">${p.TenThanhVien}</td>
                <td><span style="color: var(--danger); font-weight: bold">${formatCurrency(p.SoTienPhat)}</span></td>
                <td>${p.LyDo}</td>
                <td>${p.NgayLap.split('T')[0]}</td>
                <td><span class="status ${statusClass}">${p.TrangThaiThanhToan}</span></td>
                <td>${actionBtn}</td>
            </tr>
        `;
    });
}

async function loadPhat() {
    if(!document.getElementById('phat-table-body')) return;
    try {
        const res = await fetch(`${API_URL}/phat`);
        currentPhatList = await res.json();
        renderPhatTable(currentPhatList);
        const inp = document.getElementById('searchPhatTable');
        if(inp) {
            inp.oninput = () => {
                const q = inp.value.toLowerCase();
                renderPhatTable(currentPhatList.filter(p =>
                    (p.TenThanhVien||'').toLowerCase().includes(q) ||
                    (p.LyDo||'').toLowerCase().includes(q) ||
                    (p.TrangThaiThanhToan||'').toLowerCase().includes(q)
                ));
            };
        }
    } catch(err) { console.error(err); }
}

async function thanhToanPhat(id) {
    if(confirm('Xác nhận đã thu tiền phạt này?')) {
        try {
            const res = await fetch(`${API_URL}/phat/${id}/thanhtoan`, { method: 'PUT' });
            const result = await res.json();
            if(result.success) {
                loadPhat();
            } else { alert('Lỗi: ' + result.message); }
        } catch(err) { console.error(err); }
    }
}

// ---------------- NHÂN VIÊN ----------------
let currentNvList = [];

function renderNVTable(list) {
    const tbody = document.getElementById('nv-table-body');
    if(!tbody) return;
    tbody.innerHTML = '';
    list.forEach(nv => {
        const chucVuClass = nv.ChucVu === 'Quản lý' ? 'active' : 'inactive';
        tbody.innerHTML += `
            <tr>
                <td>#${nv.MaNV}</td>
                <td style="font-weight: 500">${nv.HoTen}</td>
                <td><span class="status ${chucVuClass}">${nv.ChucVu}</span></td>
                <td>${nv.TaiKhoan}</td>
                <td>${nv.NgayTao ? nv.NgayTao.split('T')[0] : ''}</td>
                <td>
                    <button class="btn btn-sm btn-primary" onclick="editNv(${nv.MaNV})"><i class="fa-solid fa-pen"></i></button>
                    <button class="btn btn-sm btn-danger" onclick="deleteNv(${nv.MaNV})"><i class="fa-solid fa-trash"></i></button>
                </td>
            </tr>
        `;
    });
}

async function loadNhanVien() {
    if(!document.getElementById('nv-table-body')) return;
    try {
        const res = await fetch(`${API_URL}/nhanvien`);
        currentNvList = await res.json();
        renderNVTable(currentNvList);
        const inp = document.getElementById('searchNVTable');
        if(inp) {
            inp.oninput = () => {
                const q = inp.value.toLowerCase();
                renderNVTable(currentNvList.filter(n =>
                    (n.HoTen||'').toLowerCase().includes(q) ||
                    (n.TaiKhoan||'').toLowerCase().includes(q) ||
                    (n.ChucVu||'').toLowerCase().includes(q)
                ));
            };
        }
    } catch(err) { console.error(err); }
}

function openNvModal() {
    document.getElementById('modalTitleNV').innerText = 'Thêm Nhân Viên';
    document.getElementById('nvForm').reset();
    document.getElementById('nvId').value = '';
    document.getElementById('nvMatKhau').required = true;
    document.getElementById('nvMatKhauLabel').innerText = 'Mật Khẩu';
    openModal('nvModal');
}

function editNv(id) {
    const nv = currentNvList.find(n => n.MaNV === id);
    if(nv) {
        document.getElementById('modalTitleNV').innerText = 'Sửa Nhân Viên';
        document.getElementById('nvId').value = nv.MaNV;
        document.getElementById('nvHoTen').value = nv.HoTen;
        document.getElementById('nvChucVu').value = nv.ChucVu;
        document.getElementById('nvTaiKhoan').value = nv.TaiKhoan;
        document.getElementById('nvMatKhau').value = '';
        document.getElementById('nvMatKhau').required = false;
        document.getElementById('nvMatKhauLabel').innerText = 'Mật Khẩu (để trống nếu không đổi)';
        openModal('nvModal');
    }
}

async function deleteNv(id) {
    const user = JSON.parse(localStorage.getItem('user'));
    if(user.MaNV === id) { alert('Không thể xóa tài khoản đang đăng nhập!'); return; }
    if(confirm('Bạn có chắc chắn muốn xóa nhân viên này?')) {
        try {
            await fetch(`${API_URL}/nhanvien/${id}`, { method: 'DELETE' });
            loadNhanVien();
        } catch(err) { console.error(err); }
    }
}

const nvForm = document.getElementById('nvForm');
if(nvForm) {
    nvForm.addEventListener('submit', async (e) => {
        e.preventDefault();
        const id = document.getElementById('nvId').value;
        const data = {
            HoTen: document.getElementById('nvHoTen').value,
            ChucVu: document.getElementById('nvChucVu').value,
            TaiKhoan: document.getElementById('nvTaiKhoan').value,
            MatKhau: document.getElementById('nvMatKhau').value
        };
        const method = id ? 'PUT' : 'POST';
        const url = id ? `${API_URL}/nhanvien/${id}` : `${API_URL}/nhanvien`;
        try {
            const res = await fetch(url, {
                method,
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(data)
            });
            const result = await res.json();
            if(result.success) {
                closeModal('nvModal');
                loadNhanVien();
            } else { alert('Lỗi: ' + result.message); }
        } catch(err) { console.error(err); }
    });
}
