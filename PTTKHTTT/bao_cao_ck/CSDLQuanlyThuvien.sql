-- 1. TẠO DATABASE
IF DB_ID('QL_THU_VIEN') IS NOT NULL
    DROP DATABASE QL_THU_VIEN;
GO

CREATE DATABASE QL_THU_VIEN;
GO

USE QL_THU_VIEN;
GO

-- 2. BẢNG THỂ LOẠI SÁCH
CREATE TABLE TheLoai (
    MaTheLoai   VARCHAR(15)  NOT NULL PRIMARY KEY,
    TenTheLoai  NVARCHAR(100) NOT NULL UNIQUE
);
GO

-- 3. BẢNG NHÀ XUẤT BẢN
CREATE TABLE NhaXuatBan (
    MaNXB   VARCHAR(15)   NOT NULL PRIMARY KEY,
    TenNXB  NVARCHAR(150) NOT NULL UNIQUE
);
GO

-- 4. BẢNG SÁCH
CREATE TABLE Sach (
    MaSach      VARCHAR(15)   NOT NULL PRIMARY KEY,
    TenSach      NVARCHAR(200) NOT NULL,
    TacGia      NVARCHAR(150) NULL,
    MaTheLoai   VARCHAR(15)   NOT NULL,
    MaNXB       VARCHAR(15)   NOT NULL,
    SoLuong     INT           NOT NULL DEFAULT 0,

    CONSTRAINT FK_Sach_TheLoai
        FOREIGN KEY (MaTheLoai) REFERENCES TheLoai(MaTheLoai),

    CONSTRAINT FK_Sach_NXB
        FOREIGN KEY (MaNXB) REFERENCES NhaXuatBan(MaNXB)
);
GO


-- 6. BẢNG SINH VIÊN
CREATE TABLE SinhVien (
    MaSinhVien  VARCHAR(15)   NOT NULL PRIMARY KEY,
    HoTen       NVARCHAR(100) NOT NULL,
    Lop         NVARCHAR(50)  NULL,
    Email       NVARCHAR(100) NULL,
    SDT         NVARCHAR(20)  NULL,
);
GO

-- 7. BẢNG THỦ THƯ (NHIỀU THỦ THƯ)
CREATE TABLE ThuThu (
    MaThuThu    VARCHAR(15)   NOT NULL PRIMARY KEY,
    HoTen       NVARCHAR(100) NOT NULL,
    Email       NVARCHAR(100) NULL,
    SDT         NVARCHAR(20)  NULL,
);
GO
-- 5. BẢNG NGƯỜI DÙNG (TÀI KHOẢN ĐĂNG NHẬP)
CREATE TABLE NguoiDung (
    MaNguoiDung VARCHAR(15)   NOT NULL PRIMARY KEY,
    TenDangNhap NVARCHAR(50)  NOT NULL UNIQUE,
    MatKhau     NVARCHAR(100) NOT NULL,
    VaiTro      NVARCHAR(20)  NOT NULL 
        CONSTRAINT DF_NguoiDung_VaiTro DEFAULT 'sinhvien',
    TrangThai   NVARCHAR(20)  NOT NULL 
        CONSTRAINT DF_NguoiDung_TrangThai DEFAULT N'Hoạt động',
        -- Hoạt động / Khóa

    CONSTRAINT CK_NguoiDung_VaiTro 
        CHECK (VaiTro IN ('sinhvien', 'thuthu'))
);

GO

-- 8. BẢNG PHIẾU MƯỢN
CREATE TABLE PhieuMuon (
    MaPhieuMuon VARCHAR(15)   NOT NULL PRIMARY KEY,
    MaSinhVien  VARCHAR(15)   NOT NULL,
    MaThuThu    VARCHAR(15)   NOT NULL,
    NgayMuon    DATE          NOT NULL 
        CONSTRAINT DF_PM_NgayMuon DEFAULT (GETDATE()),
    NgayHenTra  DATE          NOT NULL,
    TrangThai   NVARCHAR(20)  NOT NULL 
        CONSTRAINT DF_PM_TrangThai DEFAULT N'Đang mượn',
        -- Chỉ cho phép: Đang mượn / Đã trả / Trễ hạn

    CONSTRAINT FK_PM_SinhVien
        FOREIGN KEY (MaSinhVien) REFERENCES SinhVien(MaSinhVien),

    CONSTRAINT FK_PM_ThuThu
        FOREIGN KEY (MaThuThu) REFERENCES ThuThu(MaThuThu),

    CONSTRAINT CK_PM_TrangThai
        CHECK (TrangThai IN (N'Đang mượn', N'Đã trả', N'Trễ hạn'))
);
GO

-- 9. BẢNG CHI TIẾT MƯỢN
CREATE TABLE ChiTietMuon (
    MaCTMuon    VARCHAR(15)   NOT NULL PRIMARY KEY,
    MaPhieuMuon VARCHAR(15)   NOT NULL,
    MaSach      VARCHAR(15)   NOT NULL,
    SoLuongMuon INT           NOT NULL CONSTRAINT DF_CTM_SoLuong DEFAULT 1,
    NgayTra     DATE          NULL

    CONSTRAINT FK_CTM_PM
        FOREIGN KEY (MaPhieuMuon) REFERENCES PhieuMuon(MaPhieuMuon),

    CONSTRAINT FK_CTM_Sach
        FOREIGN KEY (MaSach) REFERENCES Sach(MaSach)
);
GO

-- 11. DỮ LIỆU MẪU

-- Thể loại
INSERT INTO TheLoai (MaTheLoai, TenTheLoai) VALUES
('TL001', N'Tiểu thuyết'),
('TL002', N'Khoa học'),
('TL003', N'CNTT'),
('TL004', N'Kinh tế');

-- Nhà xuất bản
INSERT INTO NhaXuatBan (MaNXB, TenNXB) VALUES
('NXB001', N'NXB Giáo Dục'),
('NXB002', N'NXB Trẻ'),
('NXB003', N'NXB Lao Động');

-- Sách
INSERT INTO Sach (MaSach, TenSach, TacGia, MaTheLoai, MaNXB, SoLuong) VALUES
('S001', N'Lập trình C cơ bản', N'Nguyễn Văn Lâm', 'TL003', 'NXB001', 10),
('S002', N'Những người khốn khổ', N'Victor Hugo', 'TL001', 'NXB002', 5),
('S003', N'Kinh tế học vĩ mô', N'Paul Samuelson', 'TL004', 'NXB003', 7);


-- Sinh viên
INSERT INTO SinhVien (MaSinhVien, HoTen, Lop, Email, SDT) VALUES
('SV001', N'Nguyễn Văn Sinh', N'CTK44', N'sv001@truong.edu.vn', N'0901000001'),
('SV002', N'Lê Thị Học',      N'CTK44', N'sv002@truong.edu.vn', N'0901000002');

-- Thủ thư
INSERT INTO ThuThu (MaThuThu, HoTen, Email, SDT) VALUES
('TT001', N'Trần Thị Thanh Thảo', N'bzktranthao@gmail.com', N'0862477228'),
('TT002', N'Nguyễn Trần Thị Kim Thái',  N'svthai@thuviendh.edu.vn', N'0862801009');

GO
-- Người dùng (tài khoản)
INSERT INTO NguoiDung (MaNguoiDung, TenDangNhap, MatKhau, VaiTro) VALUES
('ND001', N'sv001',  N'123456', 'sinhvien'),
('ND002', N'sv002',  N'123456', 'sinhvien'),
('ND003', N'tt001',  N'123456', 'thuthu'),
('ND004', N'tt002',  N'123456', 'thuthu');

-- PHIẾU MƯỢN
INSERT INTO PhieuMuon (MaPhieuMuon, MaSinhVien, MaThuThu, NgayMuon, NgayHenTra, TrangThai)
VALUES
('PM001', 'SV001', 'TT001', '2025-01-10', '2025-01-20', N'Đang mượn'),
('PM002', 'SV002', 'TT002', '2025-01-12', '2025-01-22', N'Đang mượn'),
('PM003', 'SV001', 'TT002', '2025-01-05', '2025-01-15', N'Đã trả'),
('PM004', 'SV002', 'TT001', '2025-01-01', '2025-01-10', N'Trễ hạn');

-- CHI TIẾT MƯỢN
INSERT INTO ChiTietMuon (MaCTMuon, MaPhieuMuon, MaSach, SoLuongMuon, NgayTra)
VALUES
('CTM001', 'PM001', 'S001', 1, NULL),
('CTM002', 'PM001', 'S002', 1, NULL),
('CTM003', 'PM002', 'S003', 1, NULL),
('CTM004', 'PM003', 'S001', 1, '2025-01-14'),
('CTM005', 'PM003', 'S003', 1, '2025-01-14'),
('CTM006', 'PM004', 'S002', 1, NULL);

DROP TABLE NguoiDung;

ALTER TABLE SinhVien DROP CONSTRAINT FK_SV_NguoiDung;
ALTER TABLE ThuThu DROP CONSTRAINT FK_ThuThu_NguoiDung;

drop table ChiTietMuon
drop table PhieuMuon
drop table NguoiDung
drop table SinhVien
drop table ThuThu
drop table Sach
drop table NhaXuatBan
drop table TheLoai