-- ============================================================================
-- نماذج وتقارير متقدمة لنظام صرف الرواتب
-- ============================================================================

-- ============================================================================
-- 1️⃣ نموذج: كشف راتب فردي
-- ============================================================================

-- استعلام شامل لكشف راتب موظف معين في فترة محددة
-- تعديل: استبدل 1 برقم الموظف و 1 برقم الفترة
SELECT 
    'بيان صرف الراتب' AS 'البند',
    NULL AS 'القيمة'
UNION ALL
SELECT '═════════════════════════════', NULL
UNION ALL
SELECT 'بيانات الموظف:', NULL
UNION ALL
SELECT 'الاسم:', e.name
FROM employees e WHERE e.id = 1
UNION ALL
SELECT 'الوظيفة:', j.title
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.id = 1
UNION ALL
SELECT 'القسم:', d.name
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE e.id = 1
UNION ALL
SELECT 'الحساب البنكي:', e.bank_account
FROM employees e WHERE e.id = 1
UNION ALL
SELECT '═════════════════════════════', NULL
UNION ALL
SELECT 'بيانات الراتب:', NULL
UNION ALL
SELECT 'الراتب الأساسي:', CONCAT(pd.base_salary, ' ريال')
FROM payroll_details pd
WHERE pd.employee_id = 1 AND pd.payroll_period_id = 1
UNION ALL
SELECT 'البدلات:', CONCAT(pd.total_allowances, ' ريال')
FROM payroll_details pd
WHERE pd.employee_id = 1 AND pd.payroll_period_id = 1
UNION ALL
SELECT 'الخصومات:', CONCAT(pd.total_deductions, ' ريال')
FROM payroll_details pd
WHERE pd.employee_id = 1 AND pd.payroll_period_id = 1
UNION ALL
SELECT '═════════════════════════════', NULL
UNION ALL
SELECT 'الصافي المستحق:', CONCAT(pd.net_salary, ' ريال')
FROM payroll_details pd
WHERE pd.employee_id = 1 AND pd.payroll_period_id = 1;

-- ============================================================================
-- 2️⃣ نموذج: كشف الرواتب الشهري (بصيغة جدول)
-- ============================================================================

-- استعلام لإنشاء جدول كشف الرواتب الكامل للفترة
-- تعديل: استبدل 'يناير 2026' باسم الفترة المطلوبة
SELECT 
    ROW_NUMBER() OVER (ORDER BY e.name) AS 'م',
    e.name AS 'اسم الموظف',
    j.title AS 'الوظيفة',
    d.name AS 'القسم',
    pd.base_salary AS 'الأساسي',
    pd.total_allowances AS 'البدلات',
    pd.total_deductions AS 'الخصومات',
    pd.net_salary AS 'الصافي',
    e.bank_account AS 'الحساب'
FROM payroll_details pd
JOIN payroll_periods pp ON pd.payroll_period_id = pp.id
JOIN employees e ON pd.employee_id = e.id
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE pp.period_name = 'يناير 2026'
ORDER BY d.name, e.name;

-- ============================================================================
-- 3️⃣ نموذج: تقرير الملخص المالي الشهري
-- ============================================================================

-- تقرير شامل للإدارة العليا
SELECT 
    '═══════════════════════════════════════' AS 'التقرير المالي الشهري',
    NULL AS 'القيمة'
UNION ALL
SELECT 'الفترة: يناير 2026', NULL
UNION ALL
SELECT 'تاريخ التقرير:', CURDATE()
UNION ALL
SELECT '═══════════════════════════════════════', NULL
UNION ALL
SELECT 'ملخص الرواتب:', NULL
UNION ALL
SELECT 'إجمالي الرواتب الأساسية:', CONCAT(
    (SELECT SUM(base_salary) FROM payroll_details WHERE payroll_period_id = 1),
    ' ريال'
)
UNION ALL
SELECT 'إجمالي البدلات:', CONCAT(
    (SELECT SUM(total_allowances) FROM payroll_details WHERE payroll_period_id = 1),
    ' ريال'
)
UNION ALL
SELECT 'إجمالي الخصومات:', CONCAT(
    (SELECT SUM(total_deductions) FROM payroll_details WHERE payroll_period_id = 1),
    ' ريال'
)
UNION ALL
SELECT '───────────────────────────────────────', NULL
UNION ALL
SELECT 'إجمالي الصافي المستحق:', CONCAT(
    fn_GetPeriodTotalPayroll(1),
    ' ريال'
)
UNION ALL
SELECT '═══════════════════════════════════════', NULL
UNION ALL
SELECT 'التوزيع حسب الأقسام:', NULL
UNION ALL
SELECT CONCAT('القسم: ', d.name), CONCAT(SUM(pd.net_salary), ' ريال')
FROM payroll_details pd
JOIN employees e ON pd.employee_id = e.id
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE pd.payroll_period_id = 1
GROUP BY d.id;

-- ============================================================================
-- 4️⃣ نموذج: تقرير تفصيلي للموظف الواحد (سجل طويل)
-- ============================================================================

-- تقرير شامل لكل موظف يوضح جميع الفترات
-- تعديل: استبدل 1 برقم الموظف
SELECT 
    e.name AS 'الموظف',
    j.title AS 'الوظيفة',
    d.name AS 'القسم',
    pp.period_name AS 'الفترة',
    pp.start_date AS 'البداية',
    pp.end_date AS 'النهاية',
    pd.base_salary AS 'الأساسي',
    pd.total_allowances AS 'البدلات',
    pd.total_deductions AS 'الخصومات',
    pd.net_salary AS 'الصافي',
    pp.status AS 'حالة الفترة'
FROM payroll_details pd
JOIN payroll_periods pp ON pd.payroll_period_id = pp.id
JOIN employees e ON pd.employee_id = e.id
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE e.id = 1
ORDER BY pp.start_date DESC;

-- ============================================================================
-- 5️⃣ نموذج: إقرار بالراتب (Salary Certificate)
-- ============================================================================

-- شهادة الراتب الشهري
-- تعديل: استبدل 1 و 1
SELECT 
    'شهادة راتب شهرية' AS 'النوع',
    NULL AS 'التفاصيل'
UNION ALL
SELECT '═════════════════════════════', NULL
UNION ALL
SELECT 'البيانات الأساسية:', NULL
UNION ALL
SELECT 'اسم الموظف:', e.name
FROM employees e WHERE id = 1
UNION ALL
SELECT 'رقم الموظف:', '1'
UNION ALL
SELECT 'الوظيفة:', j.title
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.id = 1
UNION ALL
SELECT 'القسم:', d.name
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE e.id = 1
UNION ALL
SELECT 'تاريخ التوظيف:', e.hire_date
FROM employees e WHERE id = 1
UNION ALL
SELECT '═════════════════════════════', NULL
UNION ALL
SELECT 'بيان الراتب:', NULL
UNION ALL
SELECT 'الشهر:', 'يناير 2026'
UNION ALL
SELECT 'الراتب الأساسي:', CONCAT(pd.base_salary, ' ريال')
FROM payroll_details pd WHERE employee_id = 1 AND payroll_period_id = 1
UNION ALL
SELECT 'الإضافات:', CONCAT(pd.total_allowances, ' ريال')
FROM payroll_details pd WHERE employee_id = 1 AND payroll_period_id = 1
UNION ALL
SELECT 'الخصومات:', CONCAT(pd.total_deductions, ' ريال')
FROM payroll_details pd WHERE employee_id = 1 AND payroll_period_id = 1
UNION ALL
SELECT '═════════════════════════════', NULL
UNION ALL
SELECT 'الراتب الصافي:', CONCAT(pd.net_salary, ' ريال')
FROM payroll_details pd WHERE employee_id = 1 AND payroll_period_id = 1;

-- ============================================================================
-- 6️⃣ نموذج: تقرير المقارنة (مقارنة فترتين)
-- ============================================================================

-- مقارنة الرواتب بين فترتين متتاليتين
SELECT 
    e.name AS 'الموظف',
    COALESCE(pd1.net_salary, 0) AS 'يناير 2026',
    COALESCE(pd2.net_salary, 0) AS 'فبراير 2026',
    COALESCE(pd2.net_salary, 0) - COALESCE(pd1.net_salary, 0) AS 'الفرق',
    CASE 
        WHEN COALESCE(pd2.net_salary, 0) > COALESCE(pd1.net_salary, 0) THEN 'ارتفاع'
        WHEN COALESCE(pd2.net_salary, 0) < COALESCE(pd1.net_salary, 0) THEN 'انخفاض'
        ELSE 'بدون تغيير'
    END AS 'الحالة'
FROM employees e
LEFT JOIN payroll_details pd1 ON e.id = pd1.employee_id AND pd1.payroll_period_id = 1
LEFT JOIN payroll_details pd2 ON e.id = pd2.employee_id AND pd2.payroll_period_id = 2
WHERE e.status = 'نشط'
ORDER BY ABS(COALESCE(pd2.net_salary, 0) - COALESCE(pd1.net_salary, 0)) DESC;

-- ============================================================================
-- 7️⃣ نموذج: إحصائيات الموارد البشرية
-- ============================================================================

-- تقرير شامل للموارد البشرية
SELECT 
    '═══════════════════════════════════════' AS 'تقرير الموارد البشرية',
    NULL AS 'التفاصيل'
UNION ALL
SELECT 'التاريخ:', CURDATE()
UNION ALL
SELECT '═══════════════════════════════════════', NULL
UNION ALL
SELECT 'إجمالي الموظفين:', COUNT(*)
FROM employees
UNION ALL
SELECT 'الموظفين النشطين:', COUNT(*)
FROM employees WHERE status = 'نشط'
UNION ALL
SELECT 'الموظفين المتوقفين:', COUNT(*)
FROM employees WHERE status = 'متوقف'
UNION ALL
SELECT 'الموظفين المستقيلين:', COUNT(*)
FROM employees WHERE status = 'مستقيل'
UNION ALL
SELECT '───────────────────────────────────────', NULL
UNION ALL
SELECT CONCAT('المتوسط العام للخدمة: ', 
    ROUND(AVG(DATEDIFF(CURDATE(), hire_date) / 365.25), 2), ' سنة'), NULL
FROM employees
WHERE status = 'نشط'
UNION ALL
SELECT CONCAT('أحدث توظيف: ', MAX(hire_date)), NULL
FROM employees
UNION ALL
SELECT CONCAT('أقدم موظف: ', MIN(hire_date)), NULL
FROM employees
WHERE status = 'نشط'
UNION ALL
SELECT '═══════════════════════════════════════', NULL;

-- ============================================================================
-- 8️⃣ نموذج: تقرير تصادي بسيط (للمحاسبة)
-- ============================================================================

-- تقرير بسيط وسهل الفهم للقطاع المالي
SELECT 
    'التقرير المحاسبي الشهري' AS 'البند',
    '' AS 'المبلغ'
UNION ALL
SELECT '═════════════════════════════', ''
UNION ALL
SELECT 'الفترة: يناير 2026', ''
UNION ALL
SELECT 'تاريخ الإصدار:', CURDATE()
UNION ALL
SELECT '═════════════════════════════', ''
UNION ALL
SELECT 'الإيرادات (الصادرة من الشركة):', ''
UNION ALL
SELECT 'الرواتب الأساسية:', FORMAT(
    (SELECT SUM(base_salary) FROM payroll_details WHERE payroll_period_id = 1), 2)
UNION ALL
SELECT 'البدلات:', FORMAT(
    (SELECT SUM(total_allowances) FROM payroll_details WHERE payroll_period_id = 1), 2)
UNION ALL
SELECT '───────────────────────────────', ''
UNION ALL
SELECT 'إجمالي المصروفات:', FORMAT(
    fn_GetPeriodTotalPayroll(1), 2)
UNION ALL
SELECT 'الخصومات المستقطعة:', FORMAT(
    (SELECT SUM(total_deductions) FROM payroll_details WHERE payroll_period_id = 1), 2)
UNION ALL
SELECT '═════════════════════════════', '';

-- ============================================================================
-- 9️⃣ نموذج: استعلام للتصدير إلى CSV
-- ============================================================================

-- استعلام محسن للتصدير إلى ملف Excel/CSV
SELECT 
    'م' AS '#',
    'اسم الموظف' AS 'Name',
    'الوظيفة' AS 'Job Title',
    'القسم' AS 'Department',
    'الراتب الأساسي' AS 'Base Salary',
    'البدلات' AS 'Allowances',
    'الخصومات' AS 'Deductions',
    'الصافي' AS 'Net Salary',
    'الحساب البنكي' AS 'Bank Account'
UNION ALL
SELECT 
    ROW_NUMBER() OVER (ORDER BY e.name) AS '#',
    e.name,
    j.title,
    d.name,
    pd.base_salary,
    pd.total_allowances,
    pd.total_deductions,
    pd.net_salary,
    e.bank_account
FROM payroll_details pd
JOIN employees e ON pd.employee_id = e.id
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE pd.payroll_period_id = 1
ORDER BY e.name;

-- ============================================================================
-- 🔟 نموذج: تقرير البدلات الإضافية
-- ============================================================================

-- تقرير يوضح البدلات الإضافية لكل موظف
SELECT 
    e.name AS 'الموظف',
    a.name AS 'نوع البدل',
    ea.value AS 'القيمة',
    CASE WHEN a.is_percentage = 1 THEN '%' ELSE 'ريال' END AS 'النوع',
    CASE 
        WHEN a.is_percentage = 1 THEN CONCAT(ROUND(j.base_salary * ea.value / 100, 2), ' ريال')
        ELSE CONCAT(ea.value, ' ريال')
    END AS 'المبلغ الفعلي'
FROM employees e
JOIN employee_allowances ea ON e.id = ea.employee_id
JOIN allowances a ON ea.allowance_id = a.id
JOIN jobs j ON e.job_id = j.id
WHERE e.status = 'نشط' AND (ea.end_date IS NULL OR ea.end_date >= CURDATE())
ORDER BY e.name, a.name;

-- ============================================================================
-- 1️⃣1️⃣ نموذج: تقرير الخصومات المستقطعة
-- ============================================================================

-- تقرير يوضح الخصومات المستقطعة من كل موظف
SELECT 
    e.name AS 'الموظف',
    d.name AS 'نوع الخصم',
    ed.value AS 'القيمة',
    CASE WHEN d.is_percentage = 1 THEN '%' ELSE 'ريال' END AS 'النوع',
    CASE 
        WHEN d.is_percentage = 1 THEN CONCAT(ROUND(j.base_salary * ed.value / 100, 2), ' ريال')
        ELSE CONCAT(ed.value, ' ريال')
    END AS 'المبلغ الفعلي'
FROM employees e
JOIN employee_deductions ed ON e.id = ed.employee_id
JOIN deductions d ON ed.deduction_id = d.id
JOIN jobs j ON e.job_id = j.id
WHERE e.status = 'نشط' AND (ed.end_date IS NULL OR ed.end_date >= CURDATE())
ORDER BY e.name, d.name;

-- ============================================================================
-- 1️⃣2️⃣ نموذج: جدول الرواتب (Payroll Sheet)
-- ============================================================================

-- جدول الرواتب الذي يمكن طباعته مباشرة
SELECT 
    ROW_NUMBER() OVER (PARTITION BY d.id ORDER BY e.name) AS 'ت',
    e.name AS 'الموظف',
    j.title AS 'المسمى',
    pd.base_salary AS 'أساسي',
    pd.total_allowances AS 'بدلات',
    (pd.base_salary + pd.total_allowances) AS 'الإجمالي',
    pd.total_deductions AS 'خصومات',
    pd.net_salary AS 'صافي',
    e.bank_account AS 'الحساب'
FROM payroll_details pd
JOIN employees e ON pd.employee_id = e.id
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE pd.payroll_period_id = 1
ORDER BY d.name, e.name;

-- ============================================================================
-- ملاحظات مهمة:
-- ============================================================================
-- 1. جميع الاستعلامات يمكن تصديرها إلى ملفات Excel أو PDF
-- 2. استخدم الأداة Export في MySQL Workbench أو DBeaver
-- 3. يمكن تعديل الاستعلامات حسب احتياجاتك
-- 4. تأكد من تصحيح أرقام الفترات والموظفين قبل التنفيذ
-- 5. جميع الأرقام بصيغة 2 منزلة عشرية (المبالغ بالريال)

-- ============================================================================
-- آخر تحديث: 2026-05-15
-- ============================================================================
