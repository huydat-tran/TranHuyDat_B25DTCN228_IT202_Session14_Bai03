USE RikkeiClinicDB;

-- Đầu vào cần mã bệnh nhân, mã thuốc và số lượng 
-- Cần sử dụng biến OUT để có thể in ra message
-- VÌ hệ thống cần kiểm soát giao dịch nên là cần dùng TRANSACTION
-- Bước 1: bắt đầu transaction, bước 2: kiểm tra nếu tồn kho ít hơn thì rollback để hoàn tác, bước 3: nếu hợp lệ thì bắt đầu update và trả về kết quả

DELIMITER //

CREATE PROCEDURE prc_dispense_med (
-- Truyền dữ liệu từ người dùng
	IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_status_message VARCHAR(100)
)
BEGIN 
-- Khai báo ra 3 biến để lấy dữ liệu từ database 
	DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_total DECIMAL(10,2);
    
    START TRANSACTION;
    
    SELECT stock,price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;
    -- Kiểm tra thêm nếu thuốc không tồn tại thì cần phải rollback ngay nếu không thì v_stock sẽ thành NULL và NULL thì nhỏ hơn p_quantity thì nó sẽ nhảy qua else và sai 
     IF v_stock IS NULL THEN
        ROLLBACK;
        SET p_status_message = 'Lỗi: Thuốc không tồn tại';
    -- Kiểm tra nếu sai thì hoàn tác hết
    ELSEIF v_stock < p_quantity THEN
		ROLLBACK;
		SET p_status_message = 'Lỗi: Số lượng tồn kho không đủ';
        
	ELSE	
		UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;
        
        SET v_total = p_quantity * v_price;
        
        UPDATE Patient_Invoices
        SET total_due = total_due + v_total
        WHERE patient_id = p_patient_id;
	
    COMMIT;
    
		SET p_status_message ='Đã cấp phát thành công';
        
	END IF;
    
END //

DELIMITER ;

CALL prc_dispense_med(1, 1, 10, @msg);
SELECT @msg;

CALL prc_dispense_med(1, 2, 10, @msg);
SELECT @msg;
 

        
