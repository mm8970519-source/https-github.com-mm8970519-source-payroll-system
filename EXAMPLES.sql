-- ============================================================================
-- استعلامات عملية يومية لنظام إدارة صرف الرواتب
-- ============================================================================
-- استخدم هذا الملف للعمليات اليومية والشهرية
-- انسخ الاستعلام المطلوب وشغّله في قاعدة البيانات
-- ============================================================================

-- ============================================================================
-- 📅 العمليات اليومية (Daily Operations)
-- ============================================================================

-- 1️⃣ فحص الموظفين النشطين في القسم
-- تعديل: استبدل 'تكنولوجيا المعلومات' باسم القسم المطلوب
SELECT 
    e.id,
    e.name AS 'الموظف',
    j.title AS 'الوظيفة',
    j.base_salary AS 'الراتب',
    fn_GetEmployeeNetSalary(e.id, CURDATE()) AS 'الصافي الحالي',
    e.bank_account AS 'الحساب البنكي',
    e.hire_date AS 'تاريخ التوظيف'
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE d.name = 'تكنولوجيا المعلومات' AND e.status = 'نشط'
ORDER BY e.name;

-- 2️⃣ البحث عن موظف معين
-- تعديل: استبدل 'محمد' باسم الموظف المطلوب
SELECT 
    e.id,
    e.name,
    j.title AS 'الوظيفة',
    d.name AS 'القسم',
    fn_GetEmployeeNetSalary(e.id, CURDATE()) AS 'الراتب الحالي'
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE e.name LIKE '%محمد%'
ORDER BY e.name;

-- 3️⃣ معلومات موظف محدد (الموظف #1)
-- تعديل: استبدل 1 برقم الموظف المطلوب
SELECT 
    e.name AS 'الموظف',
    j.title AS 'الوظيفة',
    d.name AS 'القسم',
    j.base_salary AS 'الراتب الأساسي',
    fn_GetEmployeeNetSalary(1, CURDATE()) AS 'الصافي الحالي',
    e.bank_account AS 'الحساب البنكي',
    e.status AS 'الحالة',
    e.hire_date AS 'تاريخ التوظيف',
    DATEDIFF(CURDATE(), e.hire_date) AS 'سنوات الخدمة'
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE e.id = 1;

-- 4️⃣ البدلات والخصومات النشطة للموظف (الموظف #1)
-- تعديل: استبدل 1 برقم الموظف المطلوب
SELECT * FROM vw_EmployeeBenefits WHERE id = 1;

-- 5️⃣ حساب صافي راتب موظف في تاريخ محدد
-- تعديل: استبدل 1 برقم الموظف و '2026-06-01' بالتاريخ المطلوب
SELECT 
    e.name AS 'الموظف',
    j.base_salary AS 'الأساسي',
    fn_GetEmployeeNetSalary(1, '2026-06-01') AS 'الصافي في التاريخ المطلوب'
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.id = 1;

-- ============================================================================
-- 🗓️ العمليات الشهرية (Monthly Operations)
-- ============================================================================

-- 6️⃣ إنشاء فترة صرف جديدة
-- تعديل: غيّر الأرقام والتواريخ حسب الفترة الجديدة
-- ملاحظة: كل فترة يجب أن تكون فريدة
INSERT INTO payroll_periods (period_name, start_date, end_date, payment_date, status) 
VALUES ('مارس 2026', '2026-03-01', '2026-03-31', '2026-04-05', 'مفتوحة');

-- للتحقق من الإدراج:
SELECT * FROM payroll_periods WHERE period_name = 'مارس 2026';

-- 7️⃣ حساب الرواتب للفترة الجديدة
-- تعديل: استبدل 3 برقم الفترة المطلوب
CALL sp_CalculatePayrollForPeriod(3);

-- للتحقق من اكتمال الحسابات:
SELECT COUNT(*) AS 'عدد الموظفين المحسوبين'
FROM payroll_details
WHERE payroll_period_id = 3;

-- 8️⃣ عرض كشف الرواتب للفترة الجديدة
-- تعديل: استبدل 'مارس 2026' باسم الفترة
SELECT 
    e.name AS 'الموظف',
    d.name AS 'القسم',
    j.title AS 'الوظيفة',
    pd.base_salary AS 'الأساسي',
    pd.total_allowances AS 'البدلات',
    pd.total_deductions AS 'الخصومات',
    pd.net_salary AS 'الصافي',
    e.bank_account AS 'الحساب البنكي'
FROM payroll_details pd
JOIN payroll_periods pp ON pd.payroll_period_id = pp.id
JOIN employees e ON pd.employee_id = e.id
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE pp.period_name = 'مارس 2026'
ORDER BY d.name, e.name;

-- 9️⃣ ملخص الرواتب حسب القسم
-- تعديل: استبدل 'مارس 2026' باسم الفترة
SELECT 
    d.name AS 'القسم',
    COUNT(pd.employee_id) AS 'عدد الموظفين',
    SUM(pd.base_salary) AS 'الرواتب الأساسية',
    SUM(pd.total_allowances) AS 'البدلات',
    SUM(pd.total_deductions) AS 'الخصومات',
    SUM(pd.net_salary) AS 'الإجمالي الصافي',
    ROUND(AVG(pd.net_salary), 2) AS 'متوسط الراتب'
FROM payroll_details pd
JOIN payroll_periods pp ON pd.payroll_period_id = pp.id
JOIN employees e ON pd.employee_id = e.id
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE pp.period_name = 'مارس 2026'
GROUP BY d.id, d.name
ORDER BY SUM(pd.net_salary) DESC;

-- 🔟 إجمالي الرواتب الشهرية
-- تعديل: استبدل 3 برقم الفترة
SELECT 
    'إجمالي الرواتب' AS 'البند',
    fn_GetPeriodTotalPayroll(3) AS 'المبلغ'
UNION ALL
SELECT 
    'عدد الموظفين',
    COUNT(*) AS 'العدد'
FROM payroll_details
WHERE payroll_period_id = 3;

-- ============================================================================
-- 💰 عمليات البدلات والخصومات
-- ============================================================================

-- 1️⃣1️⃣ إضافة بدل جديد لموظف
-- تعديل: استبدل الأرقام برقم الموظف والبدل والقيمة والتاريخ
-- مثال: إضافة بدل السكن (id=1) للموظف (id=2) بقيمة 600 من 2026-06-01
CALL sp_UpdateAllowanceValue(2, 1, 600.00, '2026-06-01');

-- للتحقق من التحديث:
SELECT * FROM vw_EmployeeBenefits WHERE id = 2;

-- 1️⃣2️⃣ إضافة خصم جديد لموظف
-- تعديل: استبدل الأرقام برقم الموظف والخصم والقيمة والتاريخ
-- مثال: إضافة خصم غياب (id=2) للموظف (id=3) بقيمة 200 من 2026-06-01
CALL sp_UpdateDeductionValue(3, 2, 200.00, '2026-06-01');

-- للتحقق من التحديث:
SELECT * FROM vw_EmployeeBenefits WHERE id = 3;

-- 1️⃣3️⃣ عرض تاريخ البدلات لموظف معين
-- تعديل: استبدل 1 برقم الموظف
SELECT 
    a.name AS 'البدل',
    ea.value AS 'القيمة',
    CASE WHEN a.is_percentage = 1 THEN '%' ELSE 'ريال' END AS 'النوع',
    ea.effective_date AS 'تاريخ البداية',
    ea.end_date AS 'تاريخ النهاية'
FROM employee_allowances ea
JOIN allowances a ON ea.allowance_id = a.id
WHERE ea.employee_id = 1
ORDER BY ea.effective_date DESC;

-- 1️⃣4️⃣ عرض تاريخ الخصومات لموظف معين
-- تعديل: استبدل 1 برقم الموظف
SELECT 
    d.name AS 'الخصم',
    ed.value AS 'القيمة',
    CASE WHEN d.is_percentage = 1 THEN '%' ELSE 'ريال' END AS 'النوع',
    ed.effective_date AS 'تاريخ البداية',
    ed.end_date AS 'تاريخ النهاية'
FROM employee_deductions ed
JOIN deductions d ON ed.deduction_id = d.id
WHERE ed.employee_id = 1
ORDER BY ed.effective_date DESC;

-- ============================================================================
-- 👤 عمليات الموظفين
-- ============================================================================

-- 1️⃣5️⃣ إضافة موظف جديد
-- تعديل: استبدل البيانات ببيانات الموظف الجديد
-- المعاملات:
-- 1. 'علي محمد' - اسم الموظف
-- 2. 2 - رقم الوظيفة
-- 3. '2026-06-01' - تاريخ التوظيف
-- 4. 'SA1234567890' - رقم الحساب البنكي
CALL sp_AddEmployee('علي محمد', 2, '2026-06-01', 'SA1234567890', @emp_id);

-- للحصول على معرف الموظف الجديد:
SELECT @emp_id AS 'معرف الموظف الجديد';

-- للتحقق من الإضافة:
SELECT * FROM employees WHERE id = @emp_id;

-- 1️⃣6️⃣ تعطيل موظف (تغيير الحالة إلى متوقف)
-- تعديل: استبدل 5 برقم الموظف المطلوب تعطيله
UPDATE employees SET status = 'متوقف' WHERE id = 5;

-- التحقق:
SELECT id, name, status FROM employees WHERE id = 5;

-- 1️⃣7️⃣ إعادة تفعيل موظف متوقف
-- تعديل: استبدل 5 برقم الموظف
UPDATE employees SET status = 'نشط' WHERE id = 5;

-- 1️⃣8️⃣ تعديل رقم الحساب البنكي لموظف
-- تعديل: استبدل الأرقام والحساب
UPDATE employees 
SET bank_account = 'SA9876543210' 
WHERE id = 1;

-- 1️⃣9️⃣ عرض الموظفين الجدد (آخر 3 أشهر)
SELECT 
    e.id,
    e.name AS 'الموظف الجديد',
    e.hire_date AS 'تاريخ التوظيف',
    DATEDIFF(CURDATE(), e.hire_date) AS 'عدد الأيام',
    j.title AS 'الوظيفة',
    d.name AS 'القسم'
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE e.hire_date >= DATE_SUB(CURDATE(), INTERVAL 3 MONTH)
ORDER BY e.hire_date DESC;

-- 2️⃣0️⃣ عرض الموظفين حسب سنوات الخدمة
SELECT 
    e.name AS 'الموظف',
    e.hire_date AS 'تاريخ التوظيف',
    DATEDIFF(CURDATE(), e.hire_date) DIV 365 AS 'سنوات',
    j.title AS 'الوظيفة',
    e.status AS 'الحالة'
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.status = 'نشط'
ORDER BY e.hire_date;

-- ============================================================================
-- 💳 عمليات الدفع والإغلاق
-- ============================================================================

-- 2️⃣1️⃣ دفع الفترة
-- تعديل: استبدل 3 برقم الفترة المطلوب دفعها
-- ملاحظة: الفترة يجب أن تكون حالتها "محسوبة" أولاً
CALL sp_PayPeriod(3);

-- للتحقق:
SELECT id, period_name, status FROM payroll_periods WHERE id = 3;

-- 2️⃣2️⃣ إغلاق الفترة
-- تعديل: استبدل 3 برقم الفترة
-- ملاحظة: يجب أن تكون الفترة مدفوعة أولاً
CALL sp_ClosePeriod(3);

-- للتحقق:
SELECT id, period_name, status FROM payroll_periods WHERE id = 3;

-- ============================================================================
-- 📊 التقارير المتقدمة
-- ============================================================================

-- 2️⃣3️⃣ تقرير الموظفين حسب نطاق الراتب
SELECT 
    'راتب متدني (أقل من 4000)' AS 'الفئة',
    COUNT(*) AS 'العدد',
    ROUND(AVG(fn_GetEmployeeNetSalary(e.id, CURDATE())), 2) AS 'المتوسط'
FROM employees e
WHERE e.status = 'نشط' AND fn_GetEmployeeNetSalary(e.id, CURDATE()) < 4000
UNION ALL
SELECT 
    'راتب متوسط (4000-5000)',
    COUNT(*),
    ROUND(AVG(fn_GetEmployeeNetSalary(e.id, CURDATE())), 2)
FROM employees e
WHERE e.status = 'نشط' AND fn_GetEmployeeNetSalary(e.id, CURDATE()) BETWEEN 4000 AND 5000
UNION ALL
SELECT 
    'راتب عالي (أكثر من 5000)',
    COUNT(*),
    ROUND(AVG(fn_GetEmployeeNetSalary(e.id, CURDATE())), 2)
FROM employees e
WHERE e.status = 'نشط' AND fn_GetEmployeeNetSalary(e.id, CURDATE()) > 5000;

-- 2️⃣4️⃣ مقارنة الرواتب حسب القسم
SELECT 
    d.name AS 'القسم',
    COUNT(e.id) AS 'عدد الموظفين',
    ROUND(AVG(j.base_salary), 2) AS 'متوسط الأساسي',
    ROUND(AVG(fn_GetEmployeeNetSalary(e.id, CURDATE())), 2) AS 'متوسط الصافي',
    MAX(fn_GetEmployeeNetSalary(e.id, CURDATE())) AS 'أعلى راتب',
    MIN(fn_GetEmployeeNetSalary(e.id, CURDATE())) AS 'أقل راتب'
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE e.status = 'نشط'
GROUP BY d.id, d.name
ORDER BY ROUND(AVG(fn_GetEmployeeNetSalary(e.id, CURDATE())), 2) DESC;

-- 2️⃣5️⃣ سجل العمليات (آخر 20 عملية)
SELECT 
    id,
    operation_type AS 'العملية',
    table_name AS 'الجدول',
    record_id AS 'معرف السجل',
    created_at AS 'التاريخ'
FROM operation_log
ORDER BY created_at DESC
LIMIT 20;

-- ============================================================================
-- 🔍 استعلامات التدقيق والتحقق
-- ============================================================================

-- 2️⃣6️⃣ التحقق من اكتمال البيانات
SELECT 
    'إجمالي الموظفين' AS 'البند',
    COUNT(*) AS 'العدد'
FROM employees
WHERE status = 'نشط'
UNION ALL
SELECT 
    'الموظفون في الفترة الأولى',
    COUNT(DISTINCT employee_id)
FROM payroll_details
WHERE payroll_period_id = 1
UNION ALL
SELECT 
    'الموظفون في الفترة الثانية',
    COUNT(DISTINCT employee_id)
FROM payroll_details
WHERE payroll_period_id = 2;

-- 2️⃣7️⃣ فحص الفترات
SELECT 
    id,
    period_name AS 'الفترة',
    start_date AS 'البداية',
    end_date AS 'النهاية',
    status AS 'الحالة',
    (SELECT COUNT(*) FROM payroll_details WHERE payroll_period_id = payroll_periods.id) AS 'عدد الرواتب',
    (SELECT SUM(net_salary) FROM payroll_details WHERE payroll_period_id = payroll_periods.id) AS 'إجمالي الصافي'
FROM payroll_periods
ORDER BY start_date DESC;

-- 2️⃣8️⃣ البحث عن المشاكل (موظف بدون وظيفة صحيحة)
SELECT 
    e.id,
    e.name,
    e.job_id,
    'خطأ: وظيفة غير موجودة' AS 'المشكلة'
FROM employees e
LEFT JOIN jobs j ON e.job_id = j.id
WHERE j.id IS NULL;

-- 2️⃣9️⃣ البحث عن المشاكل (وظيفة بدون قسم صحيح)
SELECT 
    j.id,
    j.title,
    j.department_id,
    'خطأ: قسم غير موجود' AS 'المشكلة'
FROM jobs j
LEFT JOIN departments d ON j.department_id = d.id
WHERE d.id IS NULL;

-- 3️⃣0️⃣ إحصائيات عامة للنظام
SELECT 
    'إجمالي الأقسام' AS 'البند',
    COUNT(*) AS 'العدد'
FROM departments
UNION ALL
SELECT 'إجمالي الوظائف', COUNT(*) FROM jobs
UNION ALL
SELECT 'إجمالي الموظفين', COUNT(*) FROM employees
UNION ALL
SELECT 'الموظفين النشطين', COUNT(*) FROM employees WHERE status = 'نشط'
UNION ALL
SELECT 'الموظفين المتوقفين', COUNT(*) FROM employees WHERE status = 'متوقف'
UNION ALL
SELECT 'فترات الصرف', COUNT(*) FROM payroll_periods
UNION ALL
SELECT 'السجلات المحسوبة', COUNT(*) FROM payroll_details;

-- ============================================================================
-- 💡 نصائح وحيل مفيدة
-- ============================================================================

-- إذا أردت حذف جميع البيانات والبدء من جديد:
-- TRUNCATE TABLE operation_log;
-- TRUNCATE TABLE payroll_details;
-- TRUNCATE TABLE payroll_periods;
-- (لا تحذف الجداول الأخرى إلا إذا كنت متأكداً)

-- إذا أردت عرض هيكل جدول معين:
-- DESCRIBE employees;
-- أو
-- SHOW CREATE TABLE employees\G

-- إذا أردت عرض جميع الفهارس:
-- SHOW INDEX FROM employees;

-- إذا أردت تحديث عدة موظفين:
-- UPDATE employees SET status = 'متوقف' WHERE hire_date < '2020-01-01';

-- إذا أردت عرض عدد السجلات في كل جدول:
-- SELECT table_name, table_rows 
-- FROM INFORMATION_SCHEMA.TABLES 
-- WHERE table_schema = 'payroll_system';

-- ============================================================================
-- تاريخ التحديث: 2026-05-15
-- النسخة: 1.0
-- ============================================================================
