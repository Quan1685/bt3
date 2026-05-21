// =========================================================================
// CẤU HÌNH KẾT NỐI DATABASE (SQL Server hoặc MySQL)
// Hướng dẫn: Chọn 1 trong 2 cách kết nối dưới đây. Hãy comment cách còn lại.
// (Đồng thời cấu hình các biến tương ứng trong file .env)
// =========================================================================

// =========================================================================
// CÁCH 1: KẾT NỐI VỚI MICROSOFT SQL SERVER (Mặc định)
// =========================================================================
const sql = require('mssql');
require('dotenv').config();

const config = {
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    server: process.env.DB_SERVER,
    database: process.env.DB_NAME,
    options: {
        encrypt: false, // For local testing
        trustServerCertificate: true, // Change to true for local dev / self-signed certs
    }
};

const poolPromise = new sql.ConnectionPool(config)
    .connect()
    .then(pool => {
        console.log('Connected to SQL Server successfully!');
        return pool;
    })
    .catch(err => {
        console.error('Database Connection Failed! Bad Config: ', err);
        process.exit(1);
    });

module.exports = {
    sql, poolPromise
};


// =========================================================================
// CÁCH 2: KẾT NỐI VỚI MYSQL (Bỏ comment phần bên dưới và comment phần Cách 1 ở trên)
// =========================================================================
/*
const mysql = require('mysql2/promise');
require('dotenv').config();

// Định nghĩa đối tượng sql giả lập để tránh lỗi require('mssql') trong api.js
const sql = {
    NVarChar: 'NVarChar',
    VarChar: 'VarChar',
    Int: 'Int',
    Decimal: 'Decimal',
    Date: 'Date'
};

const poolPromise = (async () => {
    try {
        const pool = await mysql.createPool({
            host: process.env.DB_SERVER, // hoặc localhost
            user: process.env.DB_USER,
            password: process.env.DB_PASSWORD,
            database: process.env.DB_NAME,
            waitForConnections: true,
            connectionLimit: 10,
            queueLimit: 0
        });
        console.log('Connected to MySQL successfully!');
        
        // Trả về một adapter giả lập giao diện của mssql pool để routes/api.js hoạt động không cần sửa đổi
        return {
            request() {
                const inputs = {};
                return {
                    input(name, type, value) {
                        inputs[name] = value;
                        return this;
                    },
                    async query(queryStr) {
                        // Chuyển đổi các câu lệnh truy vấn từ T-SQL (SQL Server) sang MySQL
                        let convertedQuery = queryStr;
                        
                        // 1. Loại bỏ tiền tố N trước chuỗi unicode (ví dụ N'Đang mượn' -> 'Đang mượn')
                        convertedQuery = convertedQuery.replace(/N'([^']*)'/g, "'$1'");
                        
                        // 2. Chuyển đổi SELECT TOP n sang LIMIT n
                        const topMatch = convertedQuery.match(/SELECT\s+TOP\s+(\d+)\s+/i);
                        let limit = null;
                        if (topMatch) {
                            limit = topMatch[1];
                            convertedQuery = convertedQuery.replace(/SELECT\s+TOP\s+\d+\s+/i, "SELECT ");
                        }
                        
                        // 3. Chuyển đổi hàm DATEADD(DAY, X, CAST(GETDATE() AS DATE))
                        convertedQuery = convertedQuery.replace(/DATEADD\(DAY,\s*(-?\d+),\s*CAST\(GETDATE\(\)\s+AS\s+DATE\)\)/gi, "DATE_ADD(CURDATE(), INTERVAL $1 DAY)");
                        
                        // 4. Chuyển đổi DATEDIFF(DAY, start, end) sang MySQL DATEDIFF(end, start)
                        convertedQuery = convertedQuery.replace(/DATEDIFF\(DAY,\s*([^,]+),\s*([^)]+)\)/gi, "DATEDIFF($2, $1)");

                        // 5. Chuyển đổi CAST(GETDATE() AS DATE) sang CURDATE()
                        convertedQuery = convertedQuery.replace(/CAST\(GETDATE\(\)\s+AS\s+DATE\)/gi, "CURDATE()");
                        
                        // 6. Chuyển đổi GETDATE() sang NOW()
                        convertedQuery = convertedQuery.replace(/GETDATE\(\)/gi, "NOW()");

                        // Thêm LIMIT vào cuối câu nếu có TOP
                        if (limit) {
                            convertedQuery += ` LIMIT ${limit}`;
                        }

                        // 7. Chuyển đổi các tham số dạng @TenThamSo sang ? của MySQL
                        const params = [];
                        const paramRegex = /@([a-zA-Z0-9_]+)/g;
                        let match;
                        while ((match = paramRegex.exec(convertedQuery)) !== null) {
                            const paramName = match[1];
                            params.push(inputs[paramName] !== undefined ? inputs[paramName] : null);
                        }
                        convertedQuery = convertedQuery.replace(paramRegex, '?');

                        // Thực thi truy vấn
                        const [rows] = await pool.query(convertedQuery, params);
                        
                        return {
                            recordset: rows,
                            recordsets: [rows]
                        };
                    },
                    async execute(procedureName) {
                        // Giả lập gọi Stored Procedure trong MySQL bằng các câu lệnh SQL thông thường
                        if (procedureName === 'sp_TraSach') {
                            const maMuon = inputs['MaMuon'];
                            
                            // 1. Lấy thông tin phiếu mượn
                            const [muonRows] = await pool.query("SELECT NgayHenTra, MaSach FROM MUON_SACH WHERE MaMuon = ? AND TrangThai IN ('Đang mượn', 'Quá hạn')", [maMuon]);
                            if (muonRows.length === 0) {
                                throw new Error('Phiếu mượn không tồn tại hoặc đã được xử lý.');
                            }
                            
                            const ngayHenTra = new Date(muonRows[0].NgayHenTra);
                            const ngayTraThuc = new Date();
                            const diffTime = ngayTraThuc - ngayHenTra;
                            const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
                            const soNgayTre = diffDays > 0 ? diffDays : 0;
                            let tienPhat = 0;
                            
                            // 2. Cập nhật trạng thái phiếu mượn thành 'Đã trả' và điền ngày trả thực tế
                            await pool.query("UPDATE MUON_SACH SET TrangThai = 'Đã trả', NgayTraThuc = CURDATE() WHERE MaMuon = ?", [maMuon]);
                            
                            // 3. Nếu trả trễ, tạo phiếu phạt
                            if (soNgayTre > 0) {
                                tienPhat = soNgayTre * 5000;
                                await pool.query("INSERT INTO PHAT (MaMuon, SoTienPhat, LyDo, NgayLap) VALUES (?, ?, ?, CURDATE())", [
                                    maMuon,
                                    tienPhat,
                                    `Trả sách trễ ${soNgayTre} ngày`
                                ]);
                            }
                            
                            const resultRow = {
                                ThongBao: 'Trả sách thành công',
                                SoNgayTre: soNgayTre,
                                TienPhat: tienPhat
                            };
                            
                            return {
                                recordsets: [[resultRow]]
                            };
                        }
                        
                        throw new Error(`Procedure ${procedureName} chưa được giả lập trong MySQL Adapter.`);
                    }
                };
            }
        };
    } catch (err) {
        console.error('MySQL Connection Failed! Bad Config: ', err);
        process.exit(1);
    }
})();

module.exports = {
    sql, poolPromise
};
*/

