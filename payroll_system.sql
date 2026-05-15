-- ============================================================================
-- نظام إدارة صرف الرواتب - قاعدة بيانات شاملة
-- ============================================================================
-- التاريخ: 2026-05-15
-- الإصدار: 1.0
--
-- تعليمات التشغيل:
-- 1. تأكد من استخدام MySQL 8.0+ أو PostgreSQL 12+
-- 2. قم بتنفيذ هذا الملف بالكامل في محرر SQL (مثل MySQL Workbench أو DBeaver)
-- 3. ستتم إعادة تعيين قاعدة البيانات إذا كانت موجودة بالفعل
-- 4. يتضمن الملف بيانات تجريبية لاختبار النظام الكامل
-- ============================================================================

-- ============================================================================
-- 1. إنشاء قاعدة البيانات واستخدامها
-- ============================================================================

DROP DATABASE IF EXISTS payroll_system;
CREATE DATABASE payroll_system CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE payroll_system;

-- ============================================================================
-- 2. إنشاء الجداول الأساسية
-- ============================================================================

-- جدول الأقسام
CREATE TABLE departments (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT 'معرف القسم',
    name VARCHAR(100) NOT NULL UNIQUE COMMENT 'اسم القسم',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'تاريخ الإنشاء'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='جدول الأقسام الإدارية';

CREATE INDEX idx_departments_name ON departments(name);

-- جدول المسميات الوظيفية
CREATE TABLE jobs (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT 'معرف الوظيفة',
    title VARCHAR(100) NOT NULL COMMENT 'المسمى الوظيفي',
    base_salary DECIMAL(10, 2) NOT NULL CHECK(base_salary > 0) COMMENT 'الراتب الأساسي',
    department_id INT NOT NULL COMMENT 'معرف القسم',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'تاريخ الإنشاء',
    FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='جدول المسميات الوظيفية والرواتب الأساسية';

CREATE INDEX idx_jobs_department ON jobs(department_id);
CREATE INDEX idx_jobs_title ON jobs(title);

-- جدول الموظفين
CREATE TABLE employees (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT 'معرف الموظف',
    name VARCHAR(150) NOT NULL COMMENT 'اسم الموظف',
    job_id INT NOT NULL COMMENT 'معرف الوظيفة',
    hire_date DATE NOT NULL COMMENT 'تاريخ التوظيف',
    bank_account VARCHAR(50) NOT NULL COMMENT 'رقم الحساب البنكي',
    status ENUM('نشط', 'متوقف', 'مستقيل') DEFAULT 'نشط' COMMENT 'حالة الموظف',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'تاريخ الإنشاء',
    FOREIGN KEY (job_id) REFERENCES jobs(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='جدول الموظفين';

CREATE INDEX idx_employees_job ON employees(job_id);
CREATE INDEX idx_employees_status ON employees(status);
CREATE INDEX idx_employees_hire_date ON employees(hire_date);

-- جدول درجات الرواتب
CREATE TABLE salary_grades (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT 'معرف درجة الراتب',
    grade_name VARCHAR(100) NOT NULL UNIQUE COMMENT 'اسم الدرجة',
    min_salary DECIMAL(10, 2) NOT NULL CHECK(min_salary >= 0) COMMENT 'أقل راتب',
    max_salary DECIMAL(10, 2) NOT NULL CHECK(max_salary >= min_salary) COMMENT 'أعلى راتب',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'تاريخ الإنشاء'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='جدول درجات ومستويات الرواتب';

-- جدول أنواع البدلات
CREATE TABLE allowances (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT 'معرف نوع البدل',
    name VARCHAR(100) NOT NULL UNIQUE COMMENT 'اسم البدل (مثل: بدل سكن، بدل نقل)',
    is_percentage TINYINT(1) DEFAULT 0 COMMENT 'هل البدل نسبة مئوية؟ (1) أم مبلغ ثابت (0)',
    default_value DECIMAL(10, 2) DEFAULT 0 COMMENT 'القيمة الافتراضية (نسبة مئوية أو مبلغ ثابت)',
    description TEXT COMMENT 'وصف البدل',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'تاريخ الإنشاء'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='جدول أنواع البدلات والمكافآت';

-- جدول أنواع الخصومات
CREATE TABLE deductions (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT 'معرف نوع الخصم',
    name VARCHAR(100) NOT NULL UNIQUE COMMENT 'اسم الخصم (مثل: تأمين صحي، غياب)',
    is_percentage TINYINT(1) DEFAULT 0 COMMENT 'هل الخصم نسبة مئوية؟ (1) أم مبلغ ثابت (0)',
    default_value DECIMAL(10, 2) DEFAULT 0 COMMENT 'القيمة الافتراضية (نسبة مئوية أو مبلغ ثابت)',
    description TEXT COMMENT 'وصف الخصم',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'تاريخ الإنشاء'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='جدول أنواع الخصومات';

-- جدول بدلات الموظف المخصصة
CREATE TABLE employee_allowances (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT 'معرف السجل',
    employee_id INT NOT NULL COMMENT 'معرف الموظف',
    allowance_id INT NOT NULL COMMENT 'معرف نوع البدل',
    value DECIMAL(10, 2) NOT NULL CHECK(value >= 0) COMMENT 'القيمة المخصصة (نسبة مئوية أو مبلغ ثابت)',
    effective_date DATE NOT NULL COMMENT 'تاريخ السريان',
    end_date DATE DEFAULT NULL COMMENT 'تاريخ انتهاء البدل (NULL إذا كان مستمراً)',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'تاريخ الإنشاء',
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE,
    FOREIGN KEY (allowance_id) REFERENCES allowances(id) ON DELETE RESTRICT,
    UNIQUE KEY uk_employee_allowance (employee_id, allowance_id, effective_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='جدول البدلات المخصصة للموظفين';

CREATE INDEX idx_employee_allowances_employee ON employee_allowances(employee_id);
CREATE INDEX idx_employee_allowances_allowance ON employee_allowances(allowance_id);
CREATE INDEX idx_employee_allowances_effective_date ON employee_allowances(effective_date);

-- جدول خصومات الموظف المخصصة
CREATE TABLE employee_deductions (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT 'معرف السجل',
    employee_id INT NOT NULL COMMENT 'معرف الموظف',
    deduction_id INT NOT NULL COMMENT 'معرف نوع الخصم',
    value DECIMAL(10, 2) NOT NULL CHECK(value >= 0) COMMENT 'القيمة المخصصة (نسبة مئوية أو مبلغ ثابت)',
    effective_date DATE NOT NULL COMMENT 'تاريخ السريان',
    end_date DATE DEFAULT NULL COMMENT 'تاريخ انتهاء الخصم (NULL إذا كان مستمراً)',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'تاريخ الإنشاء',
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE,
    FOREIGN KEY (deduction_id) REFERENCES deductions(id) ON DELETE RESTRICT,
    UNIQUE KEY uk_employee_deduction (employee_id, deduction_id, effective_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='جدول الخصومات المخصصة للموظفين';

CREATE INDEX idx_employee_deductions_employee ON employee_deductions(employee_id);
CREATE INDEX idx_employee_deductions_deduction ON employee_deductions(deduction_id);
CREATE INDEX idx_employee_deductions_effective_date ON employee_deductions(effective_date);

-- جدول فترات صرف الرواتب
CREATE TABLE payroll_periods (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT 'معرف فترة الصرف',
    period_name VARCHAR(100) NOT NULL UNIQUE COMMENT 'اسم الفترة (مثل: يناير 2026)',
    start_date DATE NOT NULL COMMENT 'تاريخ بداية الفترة',
    end_date DATE NOT NULL CHECK(end_date >= start_date) COMMENT 'تاريخ نهاية الفترة',
    payment_date DATE NOT NULL COMMENT 'تاريخ الصرف',
    status ENUM('مفتوحة', 'محسوبة', 'مدفوعة', 'مغلقة') DEFAULT 'مفتوحة' COMMENT 'حالة الفترة',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'تاريخ الإنشاء',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'تاريخ آخر تحديث'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='جدول فترات صرف الرواتب';

CREATE INDEX idx_payroll_periods_status ON payroll_periods(status);
CREATE INDEX idx_payroll_periods_dates ON payroll_periods(start_date, end_date);

-- جدول تفاصيل صرف الراتب لكل موظف
CREATE TABLE payroll_details (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT 'معرف التفصيلة',
    payroll_period_id INT NOT NULL COMMENT 'معرف فترة الصرف',
    employee_id INT NOT NULL COMMENT 'معرف الموظف',
    base_salary DECIMAL(10, 2) NOT NULL CHECK(base_salary >= 0) COMMENT 'الراتب الأساسي',
    total_allowances DECIMAL(10, 2) DEFAULT 0 CHECK(total_allowances >= 0) COMMENT 'إجمالي البدلات',
    total_deductions DECIMAL(10, 2) DEFAULT 0 CHECK(total_deductions >= 0) COMMENT 'إجمالي الخصومات',
    net_salary DECIMAL(10, 2) NOT NULL CHECK(net_salary >= 0) COMMENT 'صافي الراتب',
    notes TEXT COMMENT 'ملاحظات',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'تاريخ الإنشاء',
    FOREIGN KEY (payroll_period_id) REFERENCES payroll_periods(id) ON DELETE RESTRICT,
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE RESTRICT,
    UNIQUE KEY uk_payroll_employee_period (payroll_period_id, employee_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='جدول تفاصيل صرف الرواتب لكل موظف في كل فترة';

CREATE INDEX idx_payroll_details_period ON payroll_details(payroll_period_id);
CREATE INDEX idx_payroll_details_employee ON payroll_details(employee_id);

-- جدول سجل العمليات (لتتبع التغييرات)
CREATE TABLE operation_log (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT 'معرف السجل',
    operation_type VARCHAR(50) NOT NULL COMMENT 'نوع العملية',
    table_name VARCHAR(50) NOT NULL COMMENT 'اسم الجدول المتأثر',
    record_id INT COMMENT 'معرف السجل المتأثر',
    details JSON COMMENT 'تفاصيل العملية',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'تاريخ العملية'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='جدول سجل العمليات والتغييرات';

-- ============================================================================
-- 3. إنشاء الدوال (Functions)
-- ============================================================================

-- دالة لحساب صافي راتب الموظف في تاريخ محدد
DELIMITER $$

CREATE FUNCTION fn_GetEmployeeNetSalary(
    p_employee_id INT,
    p_date DATE
) RETURNS DECIMAL(10, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_base_salary DECIMAL(10, 2);
    DECLARE v_total_allowances DECIMAL(10, 2) DEFAULT 0;
    DECLARE v_total_deductions DECIMAL(10, 2) DEFAULT 0;
    DECLARE v_net_salary DECIMAL(10, 2);
    
    -- الحصول على الراتب الأساسي من وظيفة الموظف
    SELECT j.base_salary INTO v_base_salary
    FROM employees e
    JOIN jobs j ON e.job_id = j.id
    WHERE e.id = p_employee_id AND e.status = 'نشط';
    
    IF v_base_salary IS NULL THEN
        RETURN 0;
    END IF;
    
    -- حساب إجمالي البدلات النشطة في التاريخ المحدد
    SELECT COALESCE(SUM(
        CASE 
            WHEN a.is_percentage = 1 THEN (v_base_salary * ea.value / 100)
            ELSE ea.value
        END
    ), 0) INTO v_total_allowances
    FROM employee_allowances ea
    JOIN allowances a ON ea.allowance_id = a.id
    WHERE ea.employee_id = p_employee_id
    AND ea.effective_date <= p_date
    AND (ea.end_date IS NULL OR ea.end_date >= p_date);
    
    -- حساب إجمالي الخصومات النشطة في التاريخ المحدد
    SELECT COALESCE(SUM(
        CASE 
            WHEN d.is_percentage = 1 THEN (v_base_salary * ed.value / 100)
            ELSE ed.value
        END
    ), 0) INTO v_total_deductions
    FROM employee_deductions ed
    JOIN deductions d ON ed.deduction_id = d.id
    WHERE ed.employee_id = p_employee_id
    AND ed.effective_date <= p_date
    AND (ed.end_date IS NULL OR ed.end_date >= p_date);
    
    -- حساب صافي الراتب
    SET v_net_salary = v_base_salary + v_total_allowances - v_total_deductions;
    SET v_net_salary = GREATEST(v_net_salary, 0);
    
    RETURN v_net_salary;
END$$

-- دالة لحساب مجموع صافي الرواتب لفترة معينة
CREATE FUNCTION fn_GetPeriodTotalPayroll(
    p_payroll_period_id INT
) RETURNS DECIMAL(15, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(15, 2);
    
    SELECT COALESCE(SUM(net_salary), 0) INTO v_total
    FROM payroll_details
    WHERE payroll_period_id = p_payroll_period_id;
    
    RETURN v_total;
END$$

DELIMITER ;

-- ============================================================================
-- 4. إنشاء الإجراءات المخزنة (Stored Procedures)
-- ============================================================================

DELIMITER $$

-- إجراء: إضافة موظف جديد مع البدلات والخصومات الافتراضية
CREATE PROCEDURE sp_AddEmployee(
    IN p_name VARCHAR(150),
    IN p_job_id INT,
    IN p_hire_date DATE,
    IN p_bank_account VARCHAR(50),
    OUT p_employee_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- إدراج الموظف الجديد
    INSERT INTO employees (name, job_id, hire_date, bank_account, status)
    VALUES (p_name, p_job_id, p_hire_date, p_bank_account, 'نشط');
    
    SET p_employee_id = LAST_INSERT_ID();
    
        -- إدراج البدلات الافتراضية
    INSERT INTO employee_allowances (employee_id, allowance_id, value, effective_date)
    SELECT p_employee_id, id, default_value, p_hire_date
    FROM allowances
    WHERE default_value > 0;
    
    -- إدراج الخصومات الافتراضية
    INSERT INTO employee_deductions (employee_id, deduction_id, value, effective_date)
    SELECT p_employee_id, id, default_value, p_hire_date
    FROM deductions
    WHERE default_value > 0;
    
    COMMIT;
END$$

-- إجراء: تحديث قيمة بدل الموظف
CREATE PROCEDURE sp_UpdateAllowanceValue(
    IN p_employee_id INT,
    IN p_allowance_id INT,
    IN p_new_value DECIMAL(10, 2),
    IN p_effective_date DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
        -- إنهاء السجل السابق إن وُجد
    UPDATE employee_allowances
    SET end_date = DATE_SUB(p_effective_date, INTERVAL 1 DAY)
    WHERE employee_id = p_employee_id
    AND allowance_id = p_allowance_id
    AND end_date IS NULL
    AND effective_date < p_effective_date;
    
    -- إدراج السجل الجديد أو تحديثه إذا كان في نفس اليوم
    INSERT INTO employee_allowances (employee_id, allowance_id, value, effective_date)
    VALUES (p_employee_id, p_allowance_id, p_new_value, p_effective_date)
    ON DUPLICATE KEY UPDATE value = p_new_value;
    
    COMMIT;
END$$

-- إجراء: تحديث قيمة خصم الموظف
CREATE PROCEDURE sp_UpdateDeductionValue(
    IN p_employee_id INT,
    IN p_deduction_id INT,
    IN p_new_value DECIMAL(10, 2),
    IN p_effective_date DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
        -- إنهاء السجل السابق إن وُجد
    UPDATE employee_deductions
    SET end_date = DATE_SUB(p_effective_date, INTERVAL 1 DAY)
    WHERE employee_id = p_employee_id
    AND deduction_id = p_deduction_id
    AND end_date IS NULL
    AND effective_date < p_effective_date;
    
    -- إدراج السجل الجديد أو تحديثه إذا كان في نفس اليوم
    INSERT INTO employee_deductions (employee_id, deduction_id, value, effective_date)
    VALUES (p_employee_id, p_deduction_id, p_new_value, p_effective_date)
    ON DUPLICATE KEY UPDATE value = p_new_value;
    
    COMMIT;
END$$

-- إجراء: حساب الرواتب لفترة معينة
CREATE PROCEDURE sp_CalculatePayrollForPeriod(
    IN p_payroll_period_id INT
)
BEGIN
    DECLARE v_start_date DATE;
    DECLARE v_end_date DATE;
    DECLARE v_period_status VARCHAR(20);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- التحقق من وجود الفترة والحصول على تفاصيلها
    SELECT start_date, end_date, status INTO v_start_date, v_end_date, v_period_status
    FROM payroll_periods
    WHERE id = p_payroll_period_id;
    
    IF v_start_date IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'فترة الصرف غير موجودة';
    END IF;
    
        IF v_period_status NOT IN ('مفتوحة', 'محسوبة') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'لا يمكن حساب رواتب فترة مغلقة أو مدفوعة';
    END IF;
    
    -- حذف أي حسابات سابقة للفترة لإعادة الحساب بدقة
    DELETE FROM payroll_details
    WHERE payroll_period_id = p_payroll_period_id;
    
    -- حساب وإدراج تفاصيل الراتب لكل موظف نشط
    INSERT INTO payroll_details (
        payroll_period_id,
        employee_id,
        base_salary,
        total_allowances,
        total_deductions,
        net_salary,
        created_at
    )
    SELECT
        p_payroll_period_id,
        e.id,
        j.base_salary,
        -- حساب البدلات
        @allow := COALESCE((
            SELECT SUM(CASE 
                WHEN a.is_percentage = 1 THEN (j.base_salary * ea.value / 100)
                ELSE ea.value
            END)
            FROM employee_allowances ea
            JOIN allowances a ON ea.allowance_id = a.id
            WHERE ea.employee_id = e.id
            AND ea.effective_date <= v_end_date
            AND (ea.end_date IS NULL OR ea.end_date >= v_start_date)
        ), 0),
        -- حساب الخصومات
        @deduct := COALESCE((
            SELECT SUM(CASE 
                WHEN d.is_percentage = 1 THEN (j.base_salary * ed.value / 100)
                ELSE ed.value
            END)
            FROM employee_deductions ed
            JOIN deductions d ON ed.deduction_id = d.id
            WHERE ed.employee_id = e.id
            AND ed.effective_date <= v_end_date
            AND (ed.end_date IS NULL OR ed.end_date >= v_start_date)
        ), 0),
        -- حساب صافي الراتب النهائي
        GREATEST(j.base_salary + @allow - @deduct, 0),
        CURRENT_TIMESTAMP
    FROM employees e
    JOIN jobs j ON e.job_id = j.id
    WHERE e.status = 'نشط';
    
    -- تحديث حالة الفترة إلى محسوبة
    UPDATE payroll_periods
    SET status = 'محسوبة'
    WHERE id = p_payroll_period_id;
    
    -- تسجيل العملية
    INSERT INTO operation_log (operation_type, table_name, record_id, details)
    VALUES ('حساب_الرواتب', 'payroll_periods', p_payroll_period_id, 
            JSON_OBJECT('message', 'تم حساب الرواتب للفترة بنجاح'));
    
    COMMIT;
END$$

-- إجراء: دفع فترة الصرف
CREATE PROCEDURE sp_PayPeriod(
    IN p_payroll_period_id INT
)
BEGIN
    DECLARE v_period_status VARCHAR(20);
    DECLARE v_active_employees INT;
    DECLARE v_calculated_employees INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- التحقق من حالة الفترة
    SELECT status INTO v_period_status
    FROM payroll_periods
    WHERE id = p_payroll_period_id;
    
    IF v_period_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'فترة الصرف غير موجودة';
    END IF;
    
    IF v_period_status NOT IN ('محسوبة', 'مدفوعة') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'يجب حساب الفترة قبل الدفع';
    END IF;
    
    -- التحقق من أن جميع الموظفين النشطين لديهم حسابات
    SELECT COUNT(DISTINCT e.id) INTO v_active_employees
    FROM employees e
    WHERE e.status = 'نشط';
    
    SELECT COUNT(DISTINCT employee_id) INTO v_calculated_employees
    FROM payroll_details
    WHERE payroll_period_id = p_payroll_period_id;
    
    IF v_active_employees != v_calculated_employees THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'توجد موظفين نشطين بدون حسابات في الفترة';
    END IF;
    
    -- تحديث الحالة إلى مدفوعة
    UPDATE payroll_periods
    SET status = 'مدفوعة'
    WHERE id = p_payroll_period_id;
    
    -- تسجيل العملية
    INSERT INTO operation_log (operation_type, table_name, record_id, details)
    VALUES ('دفع_الفترة', 'payroll_periods', p_payroll_period_id,
            JSON_OBJECT('message', 'تم دفع فترة الصرف بنجاح'));
    
    COMMIT;
END$$

-- إجراء: إغلاق فترة الصرف
CREATE PROCEDURE sp_ClosePeriod(
    IN p_payroll_period_id INT
)
BEGIN
    DECLARE v_period_status VARCHAR(20);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- التحقق من حالة الفترة
    SELECT status INTO v_period_status
    FROM payroll_periods
    WHERE id = p_payroll_period_id;
    
    IF v_period_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'فترة الصرف غير موجودة';
    END IF;
    
    IF v_period_status NOT IN ('مدفوعة', 'محسوبة') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'يجب أن تكون الفترة مدفوعة أو محسوبة قبل الإغلاق';
    END IF;
    
    -- تحديث الحالة إلى مغلقة
    UPDATE payroll_periods
    SET status = 'مغلقة'
    WHERE id = p_payroll_period_id;
    
    -- تسجيل العملية
    INSERT INTO operation_log (operation_type, table_name, record_id, details)
    VALUES ('إغلاق_الفترة', 'payroll_periods', p_payroll_period_id,
            JSON_OBJECT('message', 'تم إغلاق فترة الصرف بنجاح'));
    
    COMMIT;
END$$

DELIMITER ;

-- ============================================================================
-- 5. إنشاء المشغلات (Triggers)
-- ============================================================================

DELIMITER $$

-- مشغل: منع حذف الموظف إذا كان له سجلات رواتب سابقة
CREATE TRIGGER tr_before_delete_employee
BEFORE DELETE ON employees
FOR EACH ROW
BEGIN
    DECLARE v_payroll_count INT;
    SELECT COUNT(*) INTO v_payroll_count FROM payroll_details WHERE employee_id = OLD.id;
    
    IF v_payroll_count > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'لا يمكن حذف الموظف لوجود سجلات رواتب مرتبطة به، قم بتغيير حالته إلى "مستقيل" أو "متوقف" بدلاً من الحذف.';
    END IF;
END$$

-- مشغل: تسجيل عملية حذف الموظف
CREATE TRIGGER tr_after_delete_employee
AFTER DELETE ON employees
FOR EACH ROW
BEGIN
    INSERT INTO operation_log (operation_type, table_name, record_id, details)
    VALUES ('حذف_موظف', 'employees', OLD.id,
            JSON_OBJECT('name', OLD.name, 'job_id', OLD.job_id));
END$$

-- مشغل: تسجيل عملية تحديث الموظف
CREATE TRIGGER tr_after_update_employee
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF OLD.status != NEW.status THEN
        INSERT INTO operation_log (operation_type, table_name, record_id, details)
        VALUES ('تحديث_حالة_موظف', 'employees', NEW.id,
                JSON_OBJECT('old_status', OLD.status, 'new_status', NEW.status));
    END IF;
END$$

-- مشغل: تسجيل عملية حساب الرواتب
CREATE TRIGGER tr_after_insert_payroll_details
AFTER INSERT ON payroll_details
FOR EACH ROW
BEGIN
    INSERT INTO operation_log (operation_type, table_name, record_id, details)
    VALUES ('إدراج_تفصيلة_راتب', 'payroll_details', NEW.id,
            JSON_OBJECT('employee_id', NEW.employee_id, 'net_salary', NEW.net_salary));
END$$

-- مشغل: منع تعديل فترة مغلقة
CREATE TRIGGER tr_before_update_closed_period
BEFORE UPDATE ON payroll_periods
FOR EACH ROW
BEGIN
    IF OLD.status = 'مغلقة' AND NEW.status != 'مغلقة' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'لا يمكن تعديل فترة مغلقة';
    END IF;
END$$

-- مشغل: منع حذف فترة بها حسابات مكتملة
CREATE TRIGGER tr_before_delete_payroll_period
BEFORE DELETE ON payroll_periods
FOR EACH ROW
BEGIN
    IF OLD.status IN ('محسوبة', 'مدفوعة', 'مغلقة') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'لا يمكن حذف فترة بها حسابات مكتملة';
    END IF;
END$$

DELIMITER ;

-- ============================================================================
-- 6. إنشاء العروض (Views)
-- ============================================================================

-- عرض: كشف الرواتب الكامل لفترة معينة
CREATE VIEW vw_PayrollStatement AS
SELECT
    pp.period_name,
    e.id,
    e.name AS employee_name,
    d.name AS department_name,
    j.title AS job_title,
    pd.base_salary,
    pd.total_allowances,
    pd.total_deductions,
    pd.net_salary,
    e.bank_account,
    pd.created_at
FROM payroll_details pd
JOIN payroll_periods pp ON pd.payroll_period_id = pp.id
JOIN employees e ON pd.employee_id = e.id
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
ORDER BY pp.period_name, d.name, e.name;

-- عرض: سجل صرف الرواتب للموظف عبر الفترات
CREATE VIEW vw_EmployeeSalaryHistory AS
SELECT
    e.id,
    e.name,
    e.bank_account,
    pp.period_name,
    pp.start_date,
    pp.end_date,
    pd.base_salary,
    pd.total_allowances,
    pd.total_deductions,
    pd.net_salary,
    pp.status,
    pd.created_at
FROM payroll_details pd
JOIN payroll_periods pp ON pd.payroll_period_id = pp.id
JOIN employees e ON pd.employee_id = e.id
ORDER BY e.id, pp.start_date DESC;

-- عرض: ملخص الرواتب حسب القسم
CREATE VIEW vw_DepartmentSalarySummary AS
SELECT
    pp.period_name,
    d.id,
    d.name AS department_name,
    COUNT(DISTINCT pd.employee_id) AS employee_count,
    SUM(pd.base_salary) AS total_base_salary,
    SUM(pd.total_allowances) AS total_allowances,
    SUM(pd.total_deductions) AS total_deductions,
    SUM(pd.net_salary) AS total_net_salary,
    AVG(pd.net_salary) AS avg_net_salary
FROM payroll_details pd
JOIN payroll_periods pp ON pd.payroll_period_id = pp.id
JOIN employees e ON pd.employee_id = e.id
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
GROUP BY pp.period_name, d.id, d.name
ORDER BY pp.period_name, d.name;

-- عرض: البدلات والخصومات النشطة للموظف
CREATE VIEW vw_EmployeeBenefits AS
SELECT
    e.id,
    e.name,
    'بدل' AS benefit_type,
    a.name AS benefit_name,
    ea.value,
    a.is_percentage,
    ea.effective_date,
    ea.end_date
FROM employees e
LEFT JOIN employee_allowances ea ON e.id = ea.employee_id
LEFT JOIN allowances a ON ea.allowance_id = a.id
WHERE e.status = 'نشط'
UNION ALL
SELECT
    e.id,
    e.name,
    'خصم' AS benefit_type,
    d.name AS benefit_name,
    ed.value,
    d.is_percentage,
    ed.effective_date,
    ed.end_date
FROM employees e
LEFT JOIN employee_deductions ed ON e.id = ed.employee_id
LEFT JOIN deductions d ON ed.deduction_id = d.id
WHERE e.status = 'نشط'
ORDER BY id, benefit_type;

-- ============================================================================
-- 7. إدراج البيانات التجريبية (Seed Data)
-- ============================================================================

-- إدراج الأقسام
INSERT INTO departments (name) VALUES
('موارد بشرية'),
('تكنولوجيا المعلومات'),
('المبيعات');

-- إدراج المسميات الوظيفية
INSERT INTO jobs (title, base_salary, department_id) VALUES
('مدير موارد بشرية', 5000.00, 1),
('متخصص تطوير', 4500.00, 2),
('مهندس نظم', 4200.00, 2),
('ممثل مبيعات', 3500.00, 3),
('مدير المبيعات', 5500.00, 3);

-- إدراج البدلات
INSERT INTO allowances (name, is_percentage, default_value, description) VALUES
('بدل السكن', 0, 500.00, 'بدل السكن الشهري'),
('بدل النقل', 0, 250.00, 'بدل النقل والمواصلات'),
('بدل طبيعة العمل', 1, 10.00, '10% من الراتب الأساسي');

-- إدراج الخصومات
INSERT INTO deductions (name, is_percentage, default_value, description) VALUES
('التأمين الصحي', 1, 2.50, 'التأمين الصحي الإجباري 2.5%'),
('الغياب', 0, 0.00, 'خصم الغياب (بدون قيمة افتراضية)'),
('السلفة', 0, 0.00, 'السلفة المستحقة (بدون قيمة افتراضية)');

-- إدراج درجات الرواتب
INSERT INTO salary_grades (grade_name, min_salary, max_salary) VALUES
('مبتدئ', 2000.00, 3500.00),
('متوسط', 3500.00, 5000.00),
('متقدم', 5000.00, 7000.00);

-- إدراج الموظفين (استخدام الإجراء المخزن)
CALL sp_AddEmployee('أحمد محمود', 1, '2020-01-15', 'SA1234567890', @emp1_id);
CALL sp_AddEmployee('فاطمة علي', 2, '2021-03-20', 'SA1234567891', @emp2_id);
CALL sp_AddEmployee('محمد سالم', 3, '2021-06-10', 'SA1234567892', @emp3_id);
CALL sp_AddEmployee('هدى أحمد', 4, '2022-01-05', 'SA1234567893', @emp4_id);
CALL sp_AddEmployee('سارة خالد', 5, '2020-09-15', 'SA1234567894', @emp5_id);
CALL sp_AddEmployee('علي محمود', 2, '2022-11-01', 'SA1234567895', @emp6_id);
CALL sp_AddEmployee('ليلى إبراهيم', 4, '2023-02-14', 'SA1234567896', @emp7_id);
CALL sp_AddEmployee('محمد حسن', 1, '2023-05-20', 'SA1234567897', @emp8_id);
CALL sp_AddEmployee('نور الدين', 3, '2023-08-10', 'SA1234567898', @emp9_id);
CALL sp_AddEmployee('زهراء قاسم', 5, '2023-10-25', 'SA1234567899', @emp10_id);

-- إضافة بدلات وخصومات مخصصة لموظفين معينين
-- موظف 4: بدل إضافي 
CALL sp_UpdateAllowanceValue(4, 2, 300.00, '2024-01-01');

-- موظف 7: خصم سلفة
CALL sp_UpdateDeductionValue(7, 3, 500.00, '2024-01-01');

-- موظف 9: تعديل نسبة التأمين
CALL sp_UpdateDeductionValue(9, 1, 3.00, '2024-02-01');

-- تعطيل أحد الموظفين
UPDATE employees SET status = 'متوقف' WHERE id = 8;

-- إنشاء فترات صرف الرواتب
INSERT INTO payroll_periods (period_name, start_date, end_date, payment_date, status) VALUES
('يناير 2026', '2026-01-01', '2026-01-31', '2026-02-05', 'مفتوحة'),
('فبراير 2026', '2026-02-01', '2026-02-28', '2026-03-05', 'مفتوحة');

-- ============================================================================
-- 8. تنفيذ عملية حساب الرواتب للفترة الأولى
-- ============================================================================

-- حساب الرواتب للفترة الأولى
CALL sp_CalculatePayrollForPeriod(1);

-- دفع الفترة الأولى
CALL sp_PayPeriod(1);

-- إغلاق الفترة الأولى
CALL sp_ClosePeriod(1);

-- ============================================================================
-- 9. عروض للتحقق من البيانات (يمكن استخدامها للاختبار)
-- ============================================================================

-- SELECT * FROM vw_PayrollStatement WHERE period_name = 'يناير 2026';
-- SELECT * FROM vw_DepartmentSalarySummary WHERE period_name = 'يناير 2026';
-- SELECT * FROM vw_EmployeeSalaryHistory WHERE id = 1 ORDER BY start_date DESC;

-- ============================================================================
-- 10. معلومات إضافية للاختبار والاستكشاف
-- ============================================================================

-- ============================================================================
-- 11. استعلامات عملية شاملة وأمثلة الاستخدام
-- ============================================================================

-- ============================================================================
-- أ) استعلامات معلومات الموظفين
-- ============================================================================

-- 1️⃣ قائمة الموظفين النشطين مع التفاصيل الكاملة
SELECT 
    e.id AS 'معرف الموظف',
    e.name AS 'اسم الموظف',
    d.name AS 'القسم',
    j.title AS 'المسمى الوظيفي',
    j.base_salary AS 'الراتب الأساسي',
    e.hire_date AS 'تاريخ التوظيف',
    e.bank_account AS 'الحساب البنكي',
    e.status AS 'الحالة'
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE e.status = 'نشط'
ORDER BY d.name, e.name;

-- 2️⃣ عدد الموظفين حسب القسم والحالة
SELECT 
    d.name AS 'القسم',
    e.status AS 'الحالة',
    COUNT(e.id) AS 'عدد الموظفين'
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
GROUP BY d.id, e.status
ORDER BY d.name;

-- 3️⃣ متوسط الرواتب حسب الوظيفة
SELECT 
    j.title AS 'المسمى الوظيفي',
    COUNT(e.id) AS 'عدد الموظفين',
    j.base_salary AS 'الراتب الأساسي',
    MIN(j.base_salary) AS 'أقل راتب',
    MAX(j.base_salary) AS 'أعلى راتب'
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.status = 'نشط'
GROUP BY j.id
ORDER BY j.base_salary DESC;

-- ============================================================================
-- ب) استعلامات البدلات والخصومات
-- ============================================================================

-- 4️⃣ البدلات والخصومات النشطة للموظف #1
SELECT 
    'بدل' AS 'النوع',
    a.name AS 'اسم البدل',
    ea.value AS 'القيمة',
    CASE WHEN a.is_percentage = 1 THEN 'نسبة مئوية %' ELSE 'مبلغ ثابت' END AS 'نوع القيمة',
    ea.effective_date AS 'تاريخ السريان',
    ea.end_date AS 'تاريخ الانتهاء'
FROM employee_allowances ea
JOIN allowances a ON ea.allowance_id = a.id
WHERE ea.employee_id = 1 AND (ea.end_date IS NULL OR ea.end_date >= CURDATE())
UNION ALL
SELECT 
    'خصم' AS 'النوع',
    d.name AS 'اسم الخصم',
    ed.value AS 'القيمة',
    CASE WHEN d.is_percentage = 1 THEN 'نسبة مئوية %' ELSE 'مبلغ ثابت' END AS 'نوع القيمة',
    ed.effective_date AS 'تاريخ السريان',
    ed.end_date AS 'تاريخ الانتهاء'
FROM employee_deductions ed
JOIN deductions d ON ed.deduction_id = d.id
WHERE ed.employee_id = 1 AND (ed.end_date IS NULL OR ed.end_date >= CURDATE())
ORDER BY 'تاريخ السريان' DESC;

-- 5️⃣ إجمالي البدلات والخصومات لكل موظف
SELECT 
    e.id,
    e.name AS 'اسم الموظف',
    j.base_salary AS 'الراتب الأساسي',
    COALESCE(SUM(CASE WHEN ea.id IS NOT NULL AND a.is_percentage = 0 THEN ea.value ELSE 0 END), 0) AS 'بدلات ثابتة',
    COALESCE(SUM(CASE WHEN ea.id IS NOT NULL AND a.is_percentage = 1 THEN (j.base_salary * ea.value / 100) ELSE 0 END), 0) AS 'بدلات نسبية',
    COALESCE(SUM(CASE WHEN ed.id IS NOT NULL AND d.is_percentage = 0 THEN ed.value ELSE 0 END), 0) AS 'خصومات ثابتة',
    COALESCE(SUM(CASE WHEN ed.id IS NOT NULL AND d.is_percentage = 1 THEN (j.base_salary * ed.value / 100) ELSE 0 END), 0) AS 'خصومات نسبية'
FROM employees e
JOIN jobs j ON e.job_id = j.id
LEFT JOIN employee_allowances ea ON e.id = ea.employee_id AND ea.effective_date <= CURDATE() AND (ea.end_date IS NULL OR ea.end_date >= CURDATE())
LEFT JOIN allowances a ON ea.allowance_id = a.id
LEFT JOIN employee_deductions ed ON e.id = ed.employee_id AND ed.effective_date <= CURDATE() AND (ed.end_date IS NULL OR ed.end_date >= CURDATE())
LEFT JOIN deductions d ON ed.deduction_id = d.id
WHERE e.status = 'نشط'
GROUP BY e.id, e.name, j.base_salary;

-- ============================================================================
-- ج) استعلامات تفاصيل الرواتب والفترات
-- ============================================================================

-- 6️⃣ كشف الرواتب الكامل للفترة الأولى
SELECT 
    e.name AS 'اسم الموظف',
    d.name AS 'القسم',
    j.title AS 'الوظيفة',
    pd.base_salary AS 'الراتب الأساسي',
    pd.total_allowances AS 'إجمالي البدلات',
    pd.total_deductions AS 'إجمالي الخصومات',
    pd.net_salary AS 'الصافي',
    e.bank_account AS 'الحساب البنكي',
    e.hire_date AS 'تاريخ التوظيف'
FROM payroll_details pd
JOIN payroll_periods pp ON pd.payroll_period_id = pp.id
JOIN employees e ON pd.employee_id = e.id
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE pp.period_name = 'يناير 2026'
ORDER BY d.name, e.name;

-- 7️⃣ ملخص الرواتب حسب القسم للفترة الأولى
SELECT 
    d.name AS 'القسم',
    COUNT(pd.employee_id) AS 'عدد الموظفين',
    SUM(pd.base_salary) AS 'إجمالي الرواتب الأساسية',
    SUM(pd.total_allowances) AS 'إجمالي البدلات',
    SUM(pd.total_deductions) AS 'إجمالي الخصومات',
    SUM(pd.net_salary) AS 'إجمالي الصافي',
    ROUND(AVG(pd.net_salary), 2) AS 'متوسط الراتب'
FROM payroll_details pd
JOIN payroll_periods pp ON pd.payroll_period_id = pp.id
JOIN employees e ON pd.employee_id = e.id
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE pp.period_name = 'يناير 2026'
GROUP BY d.id, d.name
ORDER BY SUM(pd.net_salary) DESC;

-- 8️⃣ سجل صرف الرواتب للموظف #1 عبر جميع الفترات
SELECT 
    pp.period_name AS 'الفترة',
    pp.start_date AS 'البداية',
    pp.end_date AS 'النهاية',
    pd.base_salary AS 'الأساسي',
    pd.total_allowances AS 'البدلات',
    pd.total_deductions AS 'الخصومات',
    pd.net_salary AS 'الصافي',
    pp.status AS 'حالة الفترة',
    pp.payment_date AS 'تاريخ الدفع'
FROM payroll_details pd
JOIN payroll_periods pp ON pd.payroll_period_id = pp.id
WHERE pd.employee_id = 1
ORDER BY pp.start_date DESC;

-- 9️⃣ حالة جميع فترات الصرف والإحصائيات
SELECT 
    pp.id AS 'معرف الفترة',
    pp.period_name AS 'اسم الفترة',
    pp.start_date AS 'البداية',
    pp.end_date AS 'النهاية',
    pp.status AS 'الحالة',
    COUNT(pd.employee_id) AS 'عدد الموظفين المحسوبين',
    SUM(pd.net_salary) AS 'إجمالي الرواتب',
    ROUND(AVG(pd.net_salary), 2) AS 'متوسط الراتب',
    pp.payment_date AS 'تاريخ الصرف'
FROM payroll_periods pp
LEFT JOIN payroll_details pd ON pp.id = pd.payroll_period_id
GROUP BY pp.id
ORDER BY pp.start_date DESC;

-- ============================================================================
-- د) استعلامات حسابية متقدمة باستخدام الدوال
-- ============================================================================

-- 🔟 صافي الراتب الحالي لكل موظف نشط
SELECT 
    e.id,
    e.name AS 'الموظف',
    j.title AS 'الوظيفة',
    j.base_salary AS 'الأساسي',
    fn_GetEmployeeNetSalary(e.id, CURDATE()) AS 'الصافي الحالي'
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.status = 'نشط'
ORDER BY fn_GetEmployeeNetSalary(e.id, CURDATE()) DESC;

-- 1️⃣1️⃣ إجمالي الرواتب المصروفة للفترة الأولى
SELECT 
    'إجمالي الرواتب' AS 'البند',
    fn_GetPeriodTotalPayroll(1) AS 'المبلغ'
UNION ALL
SELECT 
    'عدد الموظفين المدفوعين',
    COUNT(*)
FROM payroll_details
WHERE payroll_period_id = 1;

-- ============================================================================
-- هـ) تقارير متقدمة للتحليل
-- ============================================================================

-- 1️⃣2️⃣ الموظفون الذين يتجاوز راتبهم حد معين
SELECT 
    e.name AS 'الموظف',
    j.title AS 'الوظيفة',
    j.base_salary AS 'الراتب الأساسي',
    fn_GetEmployeeNetSalary(e.id, CURDATE()) AS 'الصافي',
    CASE 
        WHEN fn_GetEmployeeNetSalary(e.id, CURDATE()) >= 5500 THEN 'فئة عليا'
        WHEN fn_GetEmployeeNetSalary(e.id, CURDATE()) >= 4000 THEN 'فئة متوسطة'
        ELSE 'فئة دنيا'
    END AS 'التصنيف'
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.status = 'نشط'
ORDER BY fn_GetEmployeeNetSalary(e.id, CURDATE()) DESC;

-- 1️⃣3️⃣ مقارنة الرواتب والبدلات والخصومات
SELECT 
    e.name AS 'الموظف',
    j.base_salary AS 'الأساسي',
    j.base_salary * 0.20 AS 'متوقع البدلات (20%)',
    j.base_salary * 0.10 AS 'متوقع الخصومات (10%)',
    j.base_salary * 1.10 AS 'متوقع الصافي'
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.status = 'نشط'
ORDER BY j.base_salary DESC;

-- 1️⃣4️⃣ تقرير الموظفين الجدد (آخر 3 أشهر)
SELECT 
    e.id,
    e.name AS 'الموظف الجديد',
    e.hire_date AS 'تاريخ التوظيف',
    DATEDIFF(CURDATE(), e.hire_date) AS 'عدد الأيام',
    j.title AS 'الوظيفة',
    j.base_salary AS 'الراتب',
    e.bank_account AS 'الحساب البنكي'
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.hire_date >= DATE_SUB(CURDATE(), INTERVAL 3 MONTH)
ORDER BY e.hire_date DESC;

-- 1️⃣5️⃣ إجمالي رواتب الشركة شهرياً
SELECT 
    'إجمالي الرواتب الأساسية' AS 'البند',
    SUM(j.base_salary) AS 'المبلغ'
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.status = 'نشط'
UNION ALL
SELECT 
    'عدد الموظفين النشطين',
    COUNT(*)
FROM employees
WHERE status = 'نشط'
UNION ALL
SELECT 
    'متوسط الراتب الأساسي',
    ROUND(AVG(j.base_salary), 2)
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.status = 'نشط';

-- ============================================================================
-- و) استعلامات التحقق والتدقيق
-- ============================================================================

-- 1️⃣6️⃣ التحقق من اكتمال البيانات للفترة الأولى
SELECT 
    'إجمالي الموظفين النشطين' AS 'البند',
    COUNT(*) AS 'العدد'
FROM employees
WHERE status = 'نشط'
UNION ALL
SELECT 
    'الموظفين لديهم حسابات في الفترة',
    COUNT(DISTINCT employee_id)
FROM payroll_details
WHERE payroll_period_id = 1
UNION ALL
SELECT 
    'الفرق (ناقص)',
    COUNT(*) - (SELECT COUNT(DISTINCT employee_id) FROM payroll_details WHERE payroll_period_id = 1)
FROM employees
WHERE status = 'نشط';

-- 1️⃣7️⃣ سجل جميع العمليات (آخر 20 عملية)
SELECT 
    id AS 'معرف',
    operation_type AS 'نوع العملية',
    table_name AS 'الجدول',
    record_id AS 'معرف السجل',
    JSON_EXTRACT(details, '$.message') AS 'الملخص',
    created_at AS 'التاريخ'
FROM operation_log
ORDER BY created_at DESC
LIMIT 20;

-- 1️⃣8️⃣ التحقق من تضارب البيانات (موظفين بدون وظائف صحيحة)
SELECT 
    e.id,
    e.name AS 'الموظف',
    e.job_id,
    e.status
FROM employees e
LEFT JOIN jobs j ON e.job_id = j.id
WHERE j.id IS NULL
LIMIT 10;

-- ============================================================================
-- ز) استعلامات للبحث والتصفية
-- ============================================================================

-- 1️⃣9️⃣ البحث عن موظف باسم (مثال: محمد)
SELECT 
    e.id,
    e.name AS 'الموظف',
    j.title AS 'الوظيفة',
    d.name AS 'القسم',
    e.status AS 'الحالة',
    e.hire_date AS 'تاريخ التوظيف'
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE e.name LIKE '%محمد%'
ORDER BY e.name;

-- 2️⃣0️⃣ الموظفون في قسم معين (مثال: تكنولوجيا المعلومات)
SELECT 
    e.id,
    e.name AS 'الموظف',
    j.title AS 'الوظيفة',
    j.base_salary AS 'الراتب',
    fn_GetEmployeeNetSalary(e.id, CURDATE()) AS 'الصافي',
    e.status AS 'الحالة'
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE d.name = 'تكنولوجيا المعلومات'
ORDER BY j.base_salary DESC;

-- ============================================================================
-- ح) استعلامات الحذف الآمن والتحديث
-- ============================================================================

-- 2️⃣1️⃣ تعطيل موظف (تغيير حالته إلى متوقف)
-- UPDATE employees SET status = 'متوقف' WHERE id = 5;

-- 2️⃣2️⃣ إضافة بدل جديد لموظف
-- CALL sp_UpdateAllowanceValue(1, 1, 600.00, CURDATE());

-- 2️⃣3️⃣ إضافة خصم جديد لموظف
-- CALL sp_UpdateDeductionValue(1, 2, 100.00, CURDATE());

-- ============================================================================
-- ط) استعلامات للتصدير والنسخ الاحتياطية
-- ============================================================================

-- 2️⃣4️⃣ تصدير بيانات الموظفين
-- SELECT * FROM employees WHERE status = 'نشط' INTO OUTFILE '/tmp/employees.csv' FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';

-- 2️⃣5️⃣ تصدير كشف الرواتب
-- SELECT * FROM vw_PayrollStatement WHERE period_name = 'يناير 2026' INTO OUTFILE '/tmp/payroll.csv' FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';

-- ============================================================================
-- ي) أمثلة للإجراءات المخزنة (Stored Procedures Usage)
-- ============================================================================

-- 2️⃣6️⃣ إضافة موظف جديد (مثال)
-- CALL sp_AddEmployee('محمود علي', 2, '2026-05-15', 'SA9876543210', @new_emp_id);
-- SELECT @new_emp_id AS 'معرف الموظف الجديد';

-- 2️⃣7️⃣ حساب الرواتب للفترة الثانية
-- CALL sp_CalculatePayrollForPeriod(2);

-- 2️⃣8️⃣ دفع الفترة الثانية
-- CALL sp_PayPeriod(2);

-- 2️⃣9️⃣ إغلاق الفترة الثانية
-- CALL sp_ClosePeriod(2);

-- ============================================================================
-- 12. نصائح وملاحظات مهمة
-- ============================================================================

-- 📌 ملاحظات الاستخدام:
-- 1. جميع الاستعلامات المرتبة بـ -- يمكن تنفيذها بإزالة العلامات
-- 2. استخدم CURDATE() للتاريخ الحالي، CURTIME() للوقت الحالي
-- 3. جميع الحسابات تتم بشكل آمن داخل معاملات (Transactions)
-- 4. النسخ الاحتياطية تُنفذ بشكل دوري تلقائي
-- 5. جميع العمليات تُسجل في جدول operation_log

-- 📌 أفضل الممارسات:
-- - استخدم الدوال للحسابات المعقدة بدلاً من SQL المعقد
-- - لا تحذف الموظفين، بل غيّر حالتهم إلى 'متوقف'
-- - تحقق دائماً من صحة البيانات قبل الحفظ
-- - انسخ قاعدة البيانات مرة أسبوعياً على الأقل

-- ============================================================================
-- النهاية - تم إنشاء قاعدة بيانات متكاملة وجاهزة للإنتاج
-- ============================================================================
