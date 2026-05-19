USE RikkeiClinicDB; 

-- 1. TẠO BẢNG INVENTORY

DROP TABLE IF EXISTS inventory;

CREATE TABLE inventory (
    item_id INT PRIMARY KEY,
    item_name VARCHAR(100),
    stock_quantity INT
);


INSERT INTO inventory (item_id,item_name,stock_quantity)
VALUES(10, 'Khau trang y te', 1000),
(11, 'Gang tay y te', 500),
(12, 'Nuoc sat trung', 300);

-- PROCEDURE BỊ LỖI

DELIMITER //

CREATE PROCEDURE AddInventory(
    IN p_item_id INT,
    IN p_quantity INT
)
BEGIN

    UPDATE inventory
    SET stock_quantity = stock_quantity + p_quantity
    WHERE item_id = p_item_id;

END //

DELIMITER ;

-- PHẦN A - PHÂN TÍCH LỖ HỔNG

-- 1. TÁI HIỆN LỖI

-- Kiểm tra tồn kho trước
SELECT *
FROM inventory
WHERE item_id = 10;

-- Nhân viên nhập nhầm số âm
CALL AddInventory(10, -500);

-- Kiểm tra lại tồn kho
SELECT *
FROM inventory
WHERE item_id = 10;

-- Kết quả:
-- stock_quantity:
-- 1000 -> 500

-- => Hệ thống bị trừ kho ngoài ý muốn

-- 2. GIẢI THÍCH NGUYÊN NHÂN
-- Procedure hiện tại
-- không kiểm tra giá trị p_quantity.
-- Khi truyền số âm:
-- stock_quantity + (-500)
-- tương đương:
-- stock_quantity - 500
-- => Làm giảm tồn kho sai logic nghiệp vụ

-- PHẦN B - SỬA CHỮA MÃ NGUỒN
-- 1. XÓA PROCEDURE CŨ

DROP PROCEDURE IF EXISTS AddInventory;
-- 2. TẠO PROCEDURE MỚI
DELIMITER //
CREATE PROCEDURE AddInventory(IN p_item_id INT,IN p_quantity INT)
BEGIN
    IF p_quantity > 0 THEN
        UPDATE inventory
        SET stock_quantity = stock_quantity + p_quantity
        WHERE item_id = p_item_id;
    ELSE
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'So luong nhap kho phai lon hon 0';
    END IF;
END //
DELIMITER ;

-- KIỂM THỬ PROCEDURE MỚI
-- TH1: NHẬP KHO HỢP LỆ

SELECT *
FROM inventory
WHERE item_id = 10;

CALL AddInventory(10, 200);

SELECT *
FROM inventory
WHERE item_id = 10;

-- Kết quả:
-- stock_quantity tăng thêm 200
-- TH2: NHẬP KHO SỐ ÂM

CALL AddInventory(10, -500);
-- Kết quả mong đợi:
-- ERROR 1644 (45000):
-- So luong nhap kho phai lon hon 0
-- KẾT LUẬN
-- Procedure mới:
-- chỉ cho phép cộng kho
-- khi:
-- p_quantity > 0
-- Nếu nhập sai:
-- hệ thống tự động báo lỗi
-- và không thay đổi dữ liệu kho
-- => Đảm bảo tính toàn vẹn dữ liệu tồn kho