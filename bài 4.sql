-- BEFORE INSERT	chặn thêm lịch trùng
-- BEFORE UPDATE	chặn dời lịch trùng
drop trigger prevent_double_booking_insert;
DELIMITER //
create trigger prevent_double_booking_insert
before insert on Appointments
for each row
begin 
	-- Check ngoại lệ 1 
    -- chỉ insert khi trạng thái khác Cancelled , bác sĩ trống lichj và thời gian đặt không trùng
    if exists (
		select 1
        from appointments
        where doctor_id =  new.doctor_id 
			and appointment_date = new.appointment_date
			and status <> 'Cancelled') then 
			signal sqlstate '45000' set message_text ='Lỗi : Bác sĩ đã có lịch hẹn khung giờ này.';
	end if;
    
end; // delimiter ; 

drop trigger prevent_double_booking_update;
-- sự kiện update
DELIMITER //
create trigger prevent_double_booking_update
before update on Appointments
for each row
begin 
	if exists (
		select 1
        from appointments
        where doctor_id = new.doctor_id 
			and appointment_date = new.appointment_date
			and status <> 'Cancelled'
            and appointment_id <> old.appointment_id) then 
			signal sqlstate '45000' set message_text ='Lỗi : Bác sĩ đã có lịch hẹn khung giờ này.';
	end if;
end ;// delimiter ;
 
 -- kiểm tra 
 INSERT INTO Appointments(appointment_id,patient_id,doctor_id,appointment_date,status)
VALUES(200,1,101,'2026-07-01 08:00:00','Pending');

-- trùng giờ 
INSERT INTO Appointments(appointment_id,patient_id,doctor_id,appointment_date,status)
VALUES(200,1,101,'2026-07-01 08:00:00','Pending');

-- Lịch mới đưa vào khung giờ đang có ca 'Cancelled' →  Thành công.
INSERT INTO Appointments(appointment_id,patient_id,doctor_id,appointment_date,status)
VALUES(202,2,101,'2026-05-02 10:00:00','Pending');

-- update 
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 200;

