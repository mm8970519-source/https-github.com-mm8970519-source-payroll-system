-- ============================================================================
-- دليل التكامل والدمج - نظام صرف الرواتب
-- ============================================================================

-- ============================================================================
-- 1️⃣ التكامل مع تطبيقات ويب (PHP, Node.js, Python)
-- ============================================================================

/*
المميزات التي يمكن للتطبيق استخدامها:

1. تسجيل الدخول:
   - التحقق من الموظف: SELECT * FROM employees WHERE id = ? AND status = 'نشط'
   - عرض معلومات الموظف

2. عرض الراتب الشهري:
   - SELECT * FROM payroll_details WHERE employee_id = ? AND payroll_period_id = ?

3. عرض سجل الرواتب:
   - SELECT * FROM vw_EmployeeSalaryHistory WHERE id = ? ORDER BY start_date DESC

4. حساب الراتب الحالي:
   - SELECT fn_GetEmployeeNetSalary(?, CURDATE())

5. تحديث البيانات الشخصية:
   - UPDATE employees SET bank_account = ? WHERE id = ?

مثال في PHP:
*/

--[[
<?php
$mysqli = new mysqli("localhost", "hr_user", "password", "payroll_system");

// الحصول على معلومات الموظف
$employee_id = $_GET['emp_id'];
$result = $mysqli->query("SELECT * FROM employees WHERE id = $employee_id");
$employee = $result->fetch_assoc();

// عرض الراتب الحالي
$salary_query = $mysqli->query("SELECT fn_GetEmployeeNetSalary($employee_id, CURDATE()) AS net_salary");
$salary = $salary_query->fetch_assoc();

// عرض سجل الرواتب
$history_result = $mysqli->query("SELECT * FROM vw_EmployeeSalaryHistory WHERE id = $employee_id");
?>
]]

-- ============================================================================
-- 2️⃣ التكامل مع تطبيقات سطح المكتب (C#, Java, VB.NET)
-- ============================================================================

/*
عينات من الاتصالات والاستعلامات:

1. قراءة البيانات:
   SELECT * FROM employees WHERE status = 'نشط'
   SELECT * FROM payroll_periods ORDER BY start_date DESC
   SELECT * FROM vw_PayrollStatement WHERE period_name = ?

2. إدراج بيانات:
   CALL sp_AddEmployee(?, ?, ?, ?, @emp_id)

3. تحديث البيانات:
   CALL sp_UpdateAllowanceValue(?, ?, ?, ?)
   UPDATE employees SET status = 'متوقف' WHERE id = ?

4. حذف البيانات (آمن):
   - لا نحذف بشكل مباشر
   - نستخدم UPDATE لتغيير الحالة

مثال في C#:
*/

--[[
using MySql.Data.MySqlClient;

MySqlConnection conn = new MySqlConnection("Server=localhost;Database=payroll_system;Uid=hr_user;Pwd=password");
conn.Open();

MySqlCommand cmd = new MySqlCommand("SELECT * FROM employees WHERE id = @empId", conn);
cmd.Parameters.AddWithValue("@empId", employeeId);

MySqlDataReader reader = cmd.ExecuteReader();
while (reader.Read())
{
    string name = reader["name"].ToString();
    string status = reader["status"].ToString();
}

conn.Close();
]]

-- ============================================================================
-- 3️⃣ العمليات اليومية المتكررة
-- ============================================================================

-- الأسبوع 1: بداية الشهر
-- ─────────────────────

-- 1. التحقق من البيانات الأساسية
SELECT COUNT(*) AS 'إجمالي الموظفين النشطين'
FROM employees
WHERE status = 'نشط';

-- 2. إنشاء فترة صرف جديدة
-- INSERT INTO payroll_periods (period_name, start_date, end_date, payment_date, status)
-- VALUES ('أبريل 2026', '2026-04-01', '2026-04-30', '2026-05-05', 'مفتوحة');

-- 3. مراجعة أي تغييرات على البدلات أو الخصومات
SELECT 
    e.name,
    'تغيير' AS 'النوع',
    'اسم_البدل_أو_الخصم' AS 'التفاصيل',
    CURDATE() AS 'التاريخ'
FROM operation_log
WHERE DATE(created_at) = CURDATE()
ORDER BY created_at DESC;

-- ─────────────────────
-- الأسبوع 2-3: العملية الرئيسية
-- ─────────────────────

-- 1. حساب الرواتب
-- CALL sp_CalculatePayrollForPeriod(3);

-- 2. التحقق من اكتمال الحسابات
SELECT 
    COUNT(*) AS 'إجمالي المحسوبين',
    SUM(net_salary) AS 'إجمالي الصافي',
    MIN(net_salary) AS 'أقل راتب',
    MAX(net_salary) AS 'أعلى راتب'
FROM payroll_details
WHERE payroll_period_id = 3;

-- 3. مراجعة الرواتب الشاذة (جداً عالية أو منخفضة)
SELECT 
    e.name,
    pd.net_salary,
    'شاذ' AS 'ملاحظة'
FROM payroll_details pd
JOIN employees e ON pd.employee_id = e.id
WHERE pd.payroll_period_id = 3
AND (pd.net_salary < 2000 OR pd.net_salary > 8000);

-- ─────────────────────
-- الأسبوع 4: الدفع والإغلاق
-- ─────────────────────

-- 1. الموافقة على الدفع
-- CALL sp_PayPeriod(3);

-- 2. التحقق من حالة الفترة
SELECT 
    id,
    period_name,
    status,
    payment_date,
    (SELECT COUNT(*) FROM payroll_details WHERE payroll_period_id = payroll_periods.id) AS 'عدد الموظفين'
FROM payroll_periods
WHERE period_name = 'أبريل 2026';

-- 3. إغلاق الفترة
-- CALL sp_ClosePeriod(3);

-- ============================================================================
-- 4️⃣ العمليات الشهرية المتكررة
-- ============================================================================

-- كل شهر: مراجعة الموظفين الجدد
SELECT 
    e.name AS 'الموظف الجديد',
    e.hire_date AS 'تاريخ التوظيف',
    j.title AS 'الوظيفة',
    d.name AS 'القسم',
    'جديد - يحتاج مراجعة' AS 'الملاحظة'
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE e.hire_date >= DATE_SUB(CURDATE(), INTERVAL 1 MONTH)
AND e.status = 'نشط';

-- كل ربع سنة: مراجعة الرواتب
SELECT 
    d.name AS 'القسم',
    ROUND(AVG(fn_GetEmployeeNetSalary(e.id, CURDATE())), 2) AS 'متوسط الراتب',
    COUNT(e.id) AS 'عدد الموظفين'
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE e.status = 'نشط'
GROUP BY d.id
ORDER BY COUNT(e.id) DESC;

-- كل سنة: مراجعة سنوات الخدمة
SELECT 
    e.name AS 'الموظف',
    e.hire_date AS 'تاريخ التوظيف',
    DATEDIFF(CURDATE(), e.hire_date) DIV 365 AS 'سنوات الخدمة',
    CASE 
        WHEN DATEDIFF(CURDATE(), e.hire_date) DIV 365 = 5 THEN 'مستحق: مكافأة 5 سنوات'
        WHEN DATEDIFF(CURDATE(), e.hire_date) DIV 365 = 10 THEN 'مستحق: مكافأة 10 سنوات'
        ELSE 'عادي'
    END AS 'الملاحظة'
FROM employees
WHERE e.status = 'نشط'
ORDER BY e.hire_date;

-- ============================================================================
-- 5️⃣ حالات خاصة وحلول
-- ============================================================================

-- حالة 1: موظف أُضيف إليه بدل جديد
-- يجب تأكد من تطبيق البدل في الحسابات اللاحقة
-- الحل:
CALL sp_UpdateAllowanceValue(1, 3, 500.00, '2026-06-01');
-- ثم: CALL sp_CalculatePayrollForPeriod(next_period_id);

-- حالة 2: موظف غيّر وظيفته (وبالتالي راتبه الأساسي)
-- الحل:
-- UPDATE employees SET job_id = 3 WHERE id = 1;

-- حالة 3: خصم واحد قد يؤثر على جميع الموظفين (مثل ضريبة جديدة)
-- الحل:
-- 1. أضف الخصم الجديد: INSERT INTO deductions (name, is_percentage, default_value)
-- 2. أضفه للموظفين: CALL sp_UpdateDeductionValue(emp_id, deduction_id, value, date);

-- حالة 4: أخطاء في البيانات
-- البحث والإصلاح:
SELECT 
    e.name,
    'خطأ: راتب سالب' AS 'المشكلة'
FROM payroll_details pd
JOIN employees e ON pd.employee_id = e.id
WHERE pd.net_salary < 0
UNION ALL
SELECT 
    e.name,
    'خطأ: موظف بدون وظيفة'
FROM employees e
LEFT JOIN jobs j ON e.job_id = j.id
WHERE j.id IS NULL;

-- ============================================================================
-- 6️⃣ نسخ احتياطية وصيانة
-- ============================================================================

-- النسخ الاحتياطية:
-- ─────────────────

-- في Linux/Mac:
-- mysqldump -u hr_user -p payroll_system > ~/backups/payroll_$(date +%Y%m%d_%H%M%S).sql

-- في Windows:
-- mysqldump -u hr_user -p payroll_system > C:\backups\payroll_%date:~-4,4%%date:~-10,2%%date:~-7,2%.sql

-- استرجاع النسخة الاحتياطية:
-- mysql -u hr_user -p payroll_system < ~/backups/payroll_20260515_120000.sql

-- الصيانة الدورية:
-- ─────────────────

-- تحسين الجداول:
-- OPTIMIZE TABLE employees;
-- OPTIMIZE TABLE payroll_details;

-- فحص سلامة الجداول:
-- CHECK TABLE employees;
-- CHECK TABLE payroll_details;

-- إعادة بناء الفهارس:
-- REPAIR TABLE employees;

-- حذف السجلات القديمة (من operation_log):
-- DELETE FROM operation_log WHERE DATE(created_at) < DATE_SUB(CURDATE(), INTERVAL 6 MONTH);

-- ============================================================================
-- 7️⃣ المؤشرات الرئيسية (KPIs)
-- ============================================================================

-- متوسط تكلفة الموظف الواحد
SELECT 
    ROUND(fn_GetPeriodTotalPayroll(1) / COUNT(*), 2) AS 'متوسط الراتب الشهري'
FROM payroll_details
WHERE payroll_period_id = 1;

-- معدل نمو الرواتب
SELECT 
    ((SELECT fn_GetPeriodTotalPayroll(2) FROM DUAL) - (SELECT fn_GetPeriodTotalPayroll(1) FROM DUAL)) / 
    (SELECT fn_GetPeriodTotalPayroll(1) FROM DUAL) * 100 AS 'معدل النمو %';

-- نسبة البدلات والخصومات
SELECT 
    ROUND(SUM(total_allowances) / fn_GetPeriodTotalPayroll(1) * 100, 2) AS 'نسبة البدلات %',
    ROUND(SUM(total_deductions) / fn_GetPeriodTotalPayroll(1) * 100, 2) AS 'نسبة الخصومات %'
FROM payroll_details
WHERE payroll_period_id = 1;

-- ============================================================================
-- 8️⃣ استعلامات للتحليل والتقارير الإدارية
-- ============================================================================

-- 1. توزيع الموظفين حسب الراتب
SELECT 
    'راتب منخفض (أقل من 3500)' AS 'الفئة',
    COUNT(*) AS 'العدد',
    ROUND(COUNT(*) * 100 / (SELECT COUNT(*) FROM employees WHERE status = 'نشط'), 1) AS 'النسبة %'
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.status = 'نشط' AND j.base_salary < 3500
UNION ALL
SELECT 'راتب متوسط (3500-5000)', COUNT(*), ROUND(COUNT(*) * 100 / (SELECT COUNT(*) FROM employees WHERE status = 'نشط'), 1)
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.status = 'نشط' AND j.base_salary BETWEEN 3500 AND 5000
UNION ALL
SELECT 'راتب عالي (أكثر من 5000)', COUNT(*), ROUND(COUNT(*) * 100 / (SELECT COUNT(*) FROM employees WHERE status = 'نشط'), 1)
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.status = 'نشط' AND j.base_salary > 5000;

-- 2. توازن القوى العاملة
SELECT 
    d.name AS 'القسم',
    COUNT(e.id) AS 'عدد الموظفين',
    ROUND(SUM(j.base_salary), 0) AS 'إجمالي الرواتب',
    ROUND(AVG(j.base_salary), 0) AS 'متوسط الراتب'
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE e.status = 'نشط'
GROUP BY d.id
ORDER BY COUNT(e.id) DESC;

-- ============================================================================
-- 9️⃣ التدقيق والامتثال
-- ============================================================================

-- تدقيق البيانات المالية:
SELECT 
    'معايرة البيانات' AS 'الفحص',
    CASE 
        WHEN COUNT(*) = (SELECT COUNT(*) FROM employees WHERE status = 'نشط') THEN 'نجح'
        ELSE 'فشل'
    END AS 'النتيجة',
    COUNT(*) AS 'الموظفين المحسوبين'
FROM payroll_details
WHERE payroll_period_id = 1;

-- التحقق من عدم وجود قيم سالبة:
SELECT 
    'بيانات سليمة' AS 'الفحص',
    CASE 
        WHEN COUNT(*) = 0 THEN 'نجح'
        ELSE 'فشل: توجد قيم سالبة'
    END AS 'النتيجة'
FROM payroll_details
WHERE net_salary < 0 OR total_allowances < 0 OR total_deductions < 0;

-- ============================================================================
-- 🔟 الأتمتة الموصى بها
-- ============================================================================

/*
مهام يمكن أتمتتها باستخدام Cron (Linux) أو Task Scheduler (Windows):

1. النسخ الاحتياطية اليومية:
   0 2 * * * mysqldump -u hr_user -ppassword payroll_system > ~/backups/payroll_$(date +\%Y\%m\%d).sql

2. حساب الرواتب الشهري (في أول يوم من الشهر):
   0 0 1 * * mysql -u hr_user -ppassword payroll_system -e "CALL sp_CalculatePayrollForPeriod(next_period_id);"

3. تنظيف السجلات القديمة (كل 6 أشهر):
   0 3 1 */6 * mysql -u hr_user -ppassword payroll_system -e "DELETE FROM operation_log WHERE DATE(created_at) < DATE_SUB(CURDATE(), INTERVAL 6 MONTH);"

4. إرسال تنبيهات الأخطاء:
   */30 * * * * mysql -u hr_user -ppassword payroll_system -e "SELECT * FROM payroll_details WHERE net_salary < 0" | mail -s "Alert" admin@company.com
*/

-- ============================================================================
-- 1️⃣1️⃣ التوثيق والمراجع
-- ============================================================================

/*
وثائق إضافية:
- README.md: دليل البداية السريعة
- EXAMPLES.sql: أمثلة عملية يومية
- REPORTS.sql: نماذج التقارير

التدريب والدعم:
- اطلب من المستخدمين قراءة README.md أولاً
- وفّر أمثلة حقيقية من البيانات الفعلية
- اختبر جميع الإجراءات قبل الاستخدام الفعلي
*/

-- ============================================================================
-- آخر تحديث: 2026-05-15
-- النسخة: 1.0
-- ============================================================================
