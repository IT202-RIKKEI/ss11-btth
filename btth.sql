use RikkeiClinicDB;

-- flow:
-- nurse gui patient_id + dept_id
-- procedure master nhan du lieu
-- kiem tra khoa co ton tai khong
-- kiem tra benh nhan da completed chua
-- goi procedure phu de tim giuong trong
-- neu het giuong -> huy giao dich
-- neu con giuong -> cap nhat giuong cu va giuong moi
-- tra ve ma giuong moi + thong bao


-- procedure master:
-- IN  : patient id , dept id
-- OUT : new bed id , message

-- procedure phu:
-- IN  : dept id
-- OUT : empty bed id


drop procedure if exists FindEmptyBed;
drop procedure if exists TransferPatientBed;

delimiter //

create procedure FindEmptyBed(
    in p_dept_id int,
    out p_bed_id int
)
begin

    select bed_id
    into p_bed_id
    from Beds
    where dept_id = p_dept_id
    and patient_id is null
    limit 1;

end //

delimiter ;


delimiter //

create procedure TransferPatientBed(
    in p_patient_id int,
    in p_new_dept_id int,
    out p_new_bed_id int,
    out p_message varchar(200)
)
begin

    declare v_old_bed int;
    declare v_count int;
    declare v_status varchar(20);
    declare v_dept_name varchar(100);

    start transaction;

    select count(*)
    into v_count
    from Departments
    where dept_id = p_new_dept_id;

    if v_count = 0 then

        set p_new_bed_id = null;
        set p_message = 'Dept khong ton tai';

        rollback;

    else

        select status
        into v_status
        from Appointments
        where patient_id = p_patient_id
        limit 1;

        if v_status = 'Completed' then

            set p_new_bed_id = null;
            set p_message = 'Tu choi: benh nhan da xuat vien';

            rollback;

        else

            call FindEmptyBed(p_new_dept_id,p_new_bed_id);

            if p_new_bed_id is null then

                select dept_name
                into v_dept_name
                from Departments
                where dept_id = p_new_dept_id;

                set p_message = concat('Tu choi: Khoa ',v_dept_name,' da het giuong');

                rollback;

            else

                select bed_id
                into v_old_bed
                from Beds
                where patient_id = p_patient_id
                limit 1;

                update Beds
                set patient_id = null
                where bed_id = v_old_bed;

                update Beds
                set patient_id = p_patient_id
                where bed_id = p_new_bed_id;

                set p_message = 'Chuyen giuong thanh cong';

                commit;

            end if;

        end if;

    end if;

end //

delimiter ;


call TransferPatientBed(1,2,@bed,@msg);
select @bed,@msg;

call TransferPatientBed(1,3,@bed,@msg);
select @bed,@msg;

call TransferPatientBed(2,1,@bed,@msg);
select @bed,@msg;

call TransferPatientBed(1,99,@bed,@msg);
select @bed,@msg;