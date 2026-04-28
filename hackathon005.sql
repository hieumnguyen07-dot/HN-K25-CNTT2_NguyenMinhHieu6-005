CREATE DATABASE vegetable_management;
USE vegetable_management;

-- Tạo 4 bảng Zones , Crops , Planting_Logs , Harvests với đúng cấu trúc, kiểu dữ liệu, khóa chính, khóa ngoại.
CREATE TABLE Zones (
    zone_id VARCHAR(5) PRIMARY KEY NOT NULL,
    zone_name VARCHAR(100) NOT NULL,
    area_square_meters DECIMAL(10,2) NOT NULL,
    light_condition VARCHAR(50) NOT NULL,
    status VARCHAR(20) NOT NULL
);

CREATE TABLE Crops (
    crop_id VARCHAR(5) PRIMARY KEY NOT NULL,
    crop_name VARCHAR(100) NOT NULL,
    growth_time_days INT NOT NULL,
    water_requirement VARCHAR(50) NOT NULL,
    expected_yield DECIMAL(10,2) NOT NULL
);

CREATE TABLE Planting_Logs (
    log_id INT PRIMARY KEY NOT NULL,
    zone_id VARCHAR(5) NOT NULL,
    crop_id VARCHAR(5) NOT NULL,
    planting_date DATE NOT NULL,
    last_watered DATETIME,
    is_automated BOOLEAN NOT NULL,
    FOREIGN KEY(zone_id) REFERENCES Zones(zone_id),
    FOREIGN KEY(crop_id) REFERENCES Crops(crop_id)
);

CREATE TABLE Harvests (
    harvest_id INT PRIMARY KEY NOT NULL,
    log_id INT NOT NULL,
    harvest_date DATE NOT NULL,
    actual_yield DECIMAL(10,2) NOT NULL,
    quality_grade VARCHAR(10) NOT NULL,
    FOREIGN KEY (log_id) REFERENCES Planting_Logs(log_id)
);

-- Thêm ràng buộc UNIQUE cho cặp (zone_id, crop_id) 
ALTER TABLE Planting_Logs
ADD CONSTRAINT unique_zone_crop 
UNIQUE(zone_id, crop_id);

-- Chèn dữ liệu
INSERT INTO Zones(zone_id, zone_name, area_square_meters, light_condition, status)
VALUES (Z01, 'Khu nhà màng 01', 50.5, 'Full Sun', 'Occupied'),
(Z02, 'Khu thủy canh 02', 30.0, 'Partial Shade', 'Occupied'),
(Z03, 'Vườn rau gia vị', 15.0, 'Full Sun', 'Available'),
(Z04, 'Nhà kính trung tâm', 100.0, 'Full Sun', 'Occupied'),
(Z05, 'Khu thực nghiệm', 25.0, 'Shade', 'Maintenance');

INSERT INTO Crops( crop_id, crop_name, growth_time_days, water_requirement, expected_yield)
VALUES (C01, 'Xà lách thủy tinh', 45, 'High', 2.5),
(C02, 'Cà chua Cherry', 90, 'Medium', 5.0),
(C03, 'Cải bó xôi', 35, 'High', 1.8),
(C04, 'Dưa lưới Nhật', 85, 'Medium', 4.0),
(C05, 'Ớt chuông', 110, 'Medium', 3.5);

INSERT INTO Planting_Logs(log_id, zone_id, crop_id, planting_date, last_watered, is_automated)
VALUES (1, 'Z01', 'C02', '2025-10-01', '2025-11-10 08:00:00', 1),
(2, 'Z02', 'C01', '2025-11-05', '2025-11-10 17:30:00', 1),
(3, 'Z01', 'C03', '2025-11-08', NULL, 0),
(4, 'Z04', 'C04', '2025-09-15', '2025-11-11 09:00:00', 1),
(5, 'Z04', 'C05', '2025-11-01', '2025-11-11 10:00:00', 1);


INSERT INTO Harvests(harvest_id, log_id, harvest_date, actual_yield, quality_grade)
VALUES (1, 1, '2025-12-30', 250.0, 'A'),
(2, 4, '2025-12-10', 380.5, 'A'),
(3, 6, '2025-11-25', 65.0, 'B'),
(4, 2, '2025-12-20', 0.0, 'C');

-- Do cải tiến công nghệ, sản lượng dự kiến (expected_yield) của cây 'C01' tăng thêm 10%
UPDATE Crops
SET expected_yield = expected_yield * 1.1
WHERE crop_id = 'C01';

-- Cập nhật status của khu vực 'Z03' thành 'Maintenance'.
UPDATE Zones
SET status  = 'Maintenance'
WHERE zone_id = 'Z03';

-- Xóa các bản ghi thu hoạch có actual_yield bằng 0 hoặc quality_grade là 'C'.
DELETE FROM Harvests
WHERE actual_yield = 0 OR quality_grade = 'C';

-- Thêm ràng buộc cho cột area_square_meters: diện tích phải lớn hơn 0.
ALTER TABLE Zones
ADD CONSTRAINT chk_area 
CHECK(area_square_meters > 0);

-- Liệt kê tất cả các loại cây có thời gian sinh trưởng (growth_time_days) dưới 50 ngày.
SELECT * FROM Crops
WHERE growth_time_days < 50;

-- Lấy thông tin zone_name, area_square_meters của các khu vực có điều kiện ánh sáng là 'Full Sun'.
SELECT zone_name, area_square_meters
FROM Zones
WHERE light_condition ='Full Sun';

-- Hiển thị danh sách các loại cây gồm crop_name, expected_yield, sắp xếp theo sản lượng dự kiến giảm dần.
SELECT crop_name, expected_yield
FROM Crops
ORDER BY expected_yield DESC;

-- Lấy ra 3 nhật ký trồng trọt (Planting_Logs) mới nhất.
SELECT * FROM Planting_Logs
ORDER BY planting_date DESC LIMIT 3;

-- Hiển thị zone_name, status từ bảng Zones, bỏ qua khu vực đầu tiên và lấy 2 khu vực tiếp theo
SELECT zone_name, status
FROM Zones LIMIT 2 OFFSET 1;

-- Cập nhật last_watered thành thời gian hiện tại cho tất cả các nhật ký có is_automated = 1.
UPDATE Planting_Logs
SET last_watered = NOW()
WHERE is_automated = 1;

-- Chuyển đổi toàn bộ crop_name trong bảng Crops thành chữ in hoa.
UPDATE Crops
SET crop_name = UPPER(crop_name);

-- Hiển thị log_id, zone_name, crop_name, planting_date của các khu vực đang có cây trồng (trạng thái 'Occupied').
SELECT p.log,z.zone_name, c.crop_name, p.planting_date
FROM Planting_Logs p
JOIN Zones z ON p.zone_id = z.zone_id
JOIN Crops c ON p.crop_id = c.crop_id
WHERE z.status = 'Occupied';

-- Hiển thị tên các khu vực (zone_name) đang trồng loại cây "Cà chua Cherry".
SELECT z.zone_name
FROM Zone z
JOIN Planting_Logs p ON z.zone_id = p.zone_id
JOIN Crops c ON p.crop_id = c.crop_id
WHERE c.crop_name = "Cà chua Cherry";





