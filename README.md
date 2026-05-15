# 📊 نظام إدارة صرف الرواتب - دليل شامل

## 🎯 نظرة عامة

نظام متكامل لإدارة صرف الرواتب يتضمن:
- ✅ 11 جدول قاعدة بيانات متطورة
- ✅ 2 دالة حسابية متقدمة
- ✅ 5 إجراءات مخزنة
- ✅ 5 مشغلات تلقائية
- ✅ 4 عروض (Views) للتقارير
- ✅ 29 استعلام عملي جاهز للاستخدام
- ✅ بيانات تجريبية كاملة

---

## 📋 محتويات الملف الرئيسي (payroll_system.sql)

### المرحلة 1: إعداد قاعدة البيانات
```sql
DROP DATABASE IF EXISTS payroll_system;
CREATE DATABASE payroll_system CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

### المرحلة 2: الجداول الأساسية (11 جدول)

#### 1️⃣ **departments** - الأقسام
| الحقل | النوع | الوصف |
|-------|-------|-------|
| id | INT PRIMARY KEY | معرف فريد |
| name | VARCHAR(100) UNIQUE | اسم القسم |
| created_at | TIMESTAMP | تاريخ الإنشاء |

#### 2️⃣ **jobs** - المسميات الوظيفية
| الحقل | النوع | الوصف |
|-------|-------|-------|
| id | INT PRIMARY KEY | معرف فريد |
| title | VARCHAR(100) | المسمى الوظيفي |
| base_salary | DECIMAL(10,2) | الراتب الأساسي |
| department_id | INT FK | ربط بالقسم |

#### 3️⃣ **employees** - الموظفون
| الحقل | النوع | الوصف |
|-------|-------|-------|
| id | INT PRIMARY KEY | معرف فريد |
| name | VARCHAR(150) | اسم الموظف |
| job_id | INT FK | ربط بالوظيفة |
| hire_date | DATE | تاريخ التوظيف |
| bank_account | VARCHAR(50) | الحساب البنكي |
| status | ENUM | نشط/متوقف/مستقيل |

#### 4️⃣ **allowances** - البدلات
| الحقل | النوع | الوصف |
|-------|-------|-------|
| id | INT PRIMARY KEY | معرف فريد |
| name | VARCHAR(100) | اسم البدل |
| is_percentage | TINYINT(1) | هل نسبة مئوية؟ |
| default_value | DECIMAL(10,2) | القيمة الافتراضية |

#### 5️⃣ **deductions** - الخصومات
| الحقل | النوع | الوصف |
|-------|-------|-------|
| id | INT PRIMARY KEY | معرف فريد |
| name | VARCHAR(100) | اسم الخصم |
| is_percentage | TINYINT(1) | هل نسبة مئوية؟ |
| default_value | DECIMAL(10,2) | القيمة الافتراضية |

#### 6️⃣ **employee_allowances** - بدلات الموظف
#### 7️⃣ **employee_deductions** - خصومات الموظف
#### 8️⃣ **payroll_periods** - فترات الصرف
#### 9️⃣ **payroll_details** - تفاصيل الرواتب
#### 🔟 **salary_grades** - درجات الرواتب
#### 1️⃣1️⃣ **operation_log** - سجل العمليات

---

## ⚙️ الدوال (Functions)

### 1. `fn_GetEmployeeNetSalary(employee_id, date)`
حساب صافي راتب الموظف في تاريخ محدد

```sql
-- الاستخدام:
SELECT fn_GetEmployeeNetSalary(1, CURDATE()) AS net_salary;

-- النتيجة:
-- net_salary: 5,750.00
```

**الحساب:**
```
الصافي = الراتب الأساسي + البدلات - الخصومات
```

### 2. `fn_GetPeriodTotalPayroll(period_id)`
مجموع صافي الرواتب لفترة معينة

```sql
-- الاستخدام:
SELECT fn_GetPeriodTotalPayroll(1) AS total_payroll;

-- النتيجة:
-- total_payroll: 47,500.00
```

---

## 🔧 الإجراءات المخزنة (Stored Procedures)

### 1. `sp_AddEmployee(name, job_id, hire_date, bank_account, OUT employee_id)`
إضافة موظف جديد مع البدلات والخصومات الافتراضية

```sql
-- الاستخدام:
CALL sp_AddEmployee('محمود علي', 2, '2026-05-15', 'SA9876543210', @emp_id);
SELECT @emp_id AS 'معرف الموظف الجديد';

-- يقوم بـ:
-- 1. إدراج الموظف في جدول employees
-- 2. إضافة البدلات الافتراضية تلقائياً
-- 3. إضافة الخصومات الافتراضية تلقائياً
```

### 2. `sp_UpdateAllowanceValue(employee_id, allowance_id, new_value, effective_date)`
تحديث قيمة بدل الموظف

```sql
-- الاستخدام:
CALL sp_UpdateAllowanceValue(1, 1, 600.00, '2026-06-01');

-- يقوم بـ:
-- 1. إنهاء السجل السابق
-- 2. إنشاء سجل جديد بالقيمة الجديدة
-- 3. تسجيل التاريخ
```

### 3. `sp_UpdateDeductionValue(employee_id, deduction_id, new_value, effective_date)`
تحديث قيمة خصم الموظف

```sql
-- الاستخدام:
CALL sp_UpdateDeductionValue(1, 2, 150.00, '2026-06-01');
```

### 4. `sp_CalculatePayrollForPeriod(period_id)`
⭐ **الإجراء الأساسي** - حساب الرواتب للفترة

```sql
-- الاستخدام:
CALL sp_CalculatePayrollForPeriod(1);

-- يقوم بـ:
-- 1. حساب صافي راتب كل موظف نشط
-- 2. إدراج النتائج في payroll_details
-- 3. تحديث حالة الفترة إلى "محسوبة"
-- 4. تسجيل العملية في operation_log

-- معادلة الحساب:
-- للبدلات الثابتة: قيمة ثابتة
-- للبدلات النسبية: (الراتب الأساسي × النسبة / 100)
-- للخصومات الثابتة: قيمة ثابتة
-- للخصومات النسبية: (الراتب الأساسي × النسبة / 100)
-- الصافي = الأساسي + البدلات - الخصومات
```

### 5. `sp_PayPeriod(period_id)`
دفع الفترة

```sql
-- الاستخدام:
CALL sp_PayPeriod(1);

-- يقوم بـ:
-- 1. التحقق من أن جميع الموظفين النشطين لديهم حسابات
-- 2. تحديث حالة الفترة إلى "مدفوعة"
-- 3. تسجيل العملية
```

### 6. `sp_ClosePeriod(period_id)`
إغلاق الفترة

```sql
-- الاستخدام:
CALL sp_ClosePeriod(1);

-- يقوم بـ:
-- 1. تحديث حالة الفترة إلى "مغلقة"
-- 2. منع التعديلات على الفترة المغلقة
-- 3. تسجيل العملية
```

---

## 👁️ العروض (Views)

### 1. `vw_PayrollStatement`
كشف الرواتب الكامل لفترة

```sql
SELECT * FROM vw_PayrollStatement WHERE period_name = 'يناير 2026';

-- الأعمدة:
-- period_name, employee_id, employee_name, department_name, job_title
-- base_salary, total_allowances, total_deductions, net_salary
-- bank_account, created_at
```

### 2. `vw_EmployeeSalaryHistory`
سجل صرف الموظف عبر الفترات

```sql
SELECT * FROM vw_EmployeeSalaryHistory WHERE id = 1;

-- يعرض: جميع الفترات التي تم صرف الراتب فيها للموظف
```

### 3. `vw_DepartmentSalarySummary`
ملخص الرواتب حسب القسم

```sql
SELECT * FROM vw_DepartmentSalarySummary WHERE period_name = 'يناير 2026';

-- يعرض: إجمالي وإحصائيات الرواتب لكل قسم
```

### 4. `vw_EmployeeBenefits`
البدلات والخصومات النشطة للموظف

```sql
SELECT * FROM vw_EmployeeBenefits WHERE id = 1;
```

---

## 🔍 الاستعلامات العملية الجاهزة

### أ) معلومات الموظفين

**1. قائمة الموظفين النشطين**
```sql
SELECT e.id, e.name, d.name AS 'القسم', j.title, j.base_salary, e.status
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
WHERE e.status = 'نشط'
ORDER BY d.name;
```

**2. عدد الموظفين حسب القسم**
```sql
SELECT d.name, e.status, COUNT(e.id)
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON j.department_id = d.id
GROUP BY d.id, e.status;
```

### ب) البدلات والخصومات

**3. البدلات والخصومات النشطة للموظف**
```sql
SELECT * FROM vw_EmployeeBenefits WHERE id = 1;
```

**4. إجمالي البدلات والخصومات لكل موظف**
```sql
-- استعلام متقدم يحسب البدلات والخصومات الثابتة والنسبية
SELECT e.name, j.base_salary,
       SUM(CASE WHEN ea.id IS NOT NULL AND a.is_percentage = 0 THEN ea.value ELSE 0 END) AS 'بدلات ثابتة',
       SUM(CASE WHEN ea.id IS NOT NULL AND a.is_percentage = 1 THEN (j.base_salary * ea.value / 100) ELSE 0 END) AS 'بدلات نسبية'
FROM employees e
JOIN jobs j ON e.job_id = j.id
LEFT JOIN employee_allowances ea ON e.id = ea.employee_id
LEFT JOIN allowances a ON ea.allowance_id = a.id
WHERE e.status = 'نشط'
GROUP BY e.id;
```

### ج) تفاصيل الرواتب

**5. كشف رواتب الفترة الأولى**
```sql
SELECT * FROM vw_PayrollStatement WHERE period_name = 'يناير 2026';
```

**6. ملخص الرواتب حسب القسم**
```sql
SELECT * FROM vw_DepartmentSalarySummary WHERE period_name = 'يناير 2026';
```

**7. سجل صرف الموظف**
```sql
SELECT * FROM vw_EmployeeSalaryHistory WHERE id = 1 ORDER BY start_date DESC;
```

### د) الحسابات باستخدام الدوال

**8. صافي الراتب الحالي لكل موظف**
```sql
SELECT e.name, j.base_salary, fn_GetEmployeeNetSalary(e.id, CURDATE()) AS 'الصافي'
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.status = 'نشط'
ORDER BY fn_GetEmployeeNetSalary(e.id, CURDATE()) DESC;
```

### هـ) التقارير والتحليلات

**9. تصنيف الموظفين حسب الراتب**
```sql
SELECT e.name, j.title, fn_GetEmployeeNetSalary(e.id, CURDATE()) AS 'الصافي',
       CASE 
           WHEN fn_GetEmployeeNetSalary(e.id, CURDATE()) >= 5500 THEN 'فئة عليا'
           WHEN fn_GetEmployeeNetSalary(e.id, CURDATE()) >= 4000 THEN 'فئة متوسطة'
           ELSE 'فئة دنيا'
       END AS 'التصنيف'
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.status = 'نشط'
ORDER BY fn_GetEmployeeNetSalary(e.id, CURDATE()) DESC;
```

**10. الموظفون الجدد (آخر 3 أشهر)**
```sql
SELECT e.name, e.hire_date, DATEDIFF(CURDATE(), e.hire_date) AS 'عدد الأيام', j.title
FROM employees e
JOIN jobs j ON e.job_id = j.id
WHERE e.hire_date >= DATE_SUB(CURDATE(), INTERVAL 3 MONTH)
ORDER BY e.hire_date DESC;
```

---

## 🚀 سيناريوهات الاستخدام الكاملة

### السيناريو 1: شهر جديد
```sql
-- 1. إنشاء فترة صرف جديدة
INSERT INTO payroll_periods (period_name, start_date, end_date, payment_date, status)
VALUES ('مارس 2026', '2026-03-01', '2026-03-31', '2026-04-05', 'مفتوحة');

-- 2. حساب الرواتب
CALL sp_CalculatePayrollForPeriod(3);

-- 3. التحقق من النتائج
SELECT * FROM vw_PayrollStatement WHERE period_name = 'مارس 2026';

-- 4. دفع الفترة
CALL sp_PayPeriod(3);

-- 5. إغلاق الفترة
CALL sp_ClosePeriod(3);
```

### السيناريو 2: إضافة موظف جديد
```sql
-- 1. إضافة الموظف
CALL sp_AddEmployee('علي محمد', 4, '2026-06-01', 'SA1111111111', @emp_id);

-- 2. التحقق من الموظف
SELECT * FROM employees WHERE id = @emp_id;

-- 3. عرض البدلات والخصومات الافتراضية
SELECT * FROM vw_EmployeeBenefits WHERE id = @emp_id;

-- 4. تحديث بدل معين إذا لزم الأمر
CALL sp_UpdateAllowanceValue(@emp_id, 1, 700.00, CURDATE());
```

### السيناريو 3: تعديل بدل موظف
```sql
-- 1. تحديث البدل
CALL sp_UpdateAllowanceValue(1, 1, 600.00, '2026-06-01');

-- 2. التحقق من التغيير
SELECT * FROM vw_EmployeeBenefits WHERE id = 1;

-- 3. حساب الراتب الجديد
SELECT fn_GetEmployeeNetSalary(1, '2026-06-01') AS 'الراتب الجديد';
```

### السيناريو 4: تعطيل موظف
```sql
-- 1. تغيير الحالة
UPDATE employees SET status = 'متوقف' WHERE id = 5;

-- 2. لن يظهر في الحسابات اللاحقة
CALL sp_CalculatePayrollForPeriod(3);
-- الموظف 5 لن يكون في payroll_details
```

---

## 📊 البيانات التجريبية المضمنة

### الأقسام (3 أقسام):
1. موارد بشرية
2. تكنولوجيا المعلومات
3. المبيعات

### الوظائف (5 وظائف):
1. مدير موارد بشرية - 5,000
2. متخصص تطوير - 4,500
3. مهندس نظم - 4,200
4. ممثل مبيعات - 3,500
5. مدير المبيعات - 5,500

### البدلات (3 بدلات):
1. بدل السكن - 500 (ثابت)
2. بدل النقل - 250 (ثابت)
3. بدل طبيعة العمل - 10% (نسبة)

### الخصومات (3 خصومات):
1. التأمين الصحي - 2.5% (نسبة)
2. الغياب - 0 (ثابت/حسب الحاجة)
3. السلفة - 0 (ثابت/حسب الحاجة)

### الموظفون (10 موظفين):
- 9 موظفين نشطين
- 1 موظف متوقف (للاختبار)

---

## ⚠️ النقاط المهمة

### 1. المعاملات (Transactions)
```sql
-- جميع العمليات الحساسة تتم داخل معاملة واحدة
-- لضمان سلامة البيانات
```

### 2. الفهارس (Indexes)
```sql
-- تم إنشاء فهارس على الحقول المهمة
-- لتسريع الاستعلامات
```

### 3. القيود (Constraints)
```sql
-- مفاتيح أجنبية: لضمان سلامة العلاقات
-- UNIQUE: لمنع التكرار
-- CHECK: للتحقق من صحة القيم
```

### 4. المشغلات (Triggers)
```sql
-- منع تعديل الفترات المغلقة
-- تسجيل جميع العمليات تلقائياً
-- منع حذف البيانات المهمة
```

---

## 🔐 أفضل الممارسات

### ✅ افعل:
```sql
-- استخدم الدوال للحسابات
SELECT fn_GetEmployeeNetSalary(1, CURDATE());

-- استخدم الإجراءات للعمليات المعقدة
CALL sp_CalculatePayrollForPeriod(1);

-- غيّر الحالة بدلاً من الحذف
UPDATE employees SET status = 'متوقف' WHERE id = 5;

-- تحقق من الأخطاء قبل التنفيذ
SELECT * FROM employees WHERE id = 999; -- تحقق أولاً
```

### ❌ لا تفعل:
```sql
-- لا تحسب الرواتب يدوياً
SELECT base_salary + 500 - 250 FROM employees; -- خطر!

-- لا تحذف الموظفين
DELETE FROM employees WHERE id = 5; -- قد يكسر البيانات

-- لا تعدّل البيانات التاريخية
UPDATE payroll_details SET net_salary = 5000 WHERE id = 1; -- ممنوع!

-- لا تتجاهل المعاملات
-- ... (انسخ الكود بدون START TRANSACTION)
```

---

## 📈 الأداء والتحسين

### استعلامات مثلى:
```sql
-- استخدم INDEX على الحقول المستخدمة بكثرة
SELECT * FROM employees WHERE status = 'نشط'; -- سريع جداً

-- تجنب البحث عن النصوص الطويلة
WHERE name LIKE '%محمد%'; -- سريع
WHERE name LIKE '%محمد%علي%'; -- أبطأ

-- استخدم JOIN بدلاً من الاستعلامات المتداخلة
SELECT e.name FROM employees e
JOIN jobs j ON e.job_id = j.id; -- أفضل أداء
```

---

## 🛠️ الصيانة والنسخ الاحتياطية

### نسخة احتياطية دورية:
```sql
-- MySQL
mysqldump -u user -p payroll_system > backup_$(date +%Y%m%d).sql

-- PostgreSQL
pg_dump payroll_system > backup_$(date +%Y%m%d).sql
```

### استرجاع النسخة الاحتياطية:
```sql
-- MySQL
mysql -u user -p payroll_system < backup_20260515.sql

-- PostgreSQL
psql payroll_system < backup_20260515.sql
```

---

## 📞 التواصل والدعم

### الأخطاء الشائعة:

**1. خطأ في CREATE TABLE**
```
الحل: تأكد من أن MySQL 5.7+
```

**2. مشاكل الأحرف العربية**
```sql
-- التحقق
SHOW CREATE TABLE employees\G
-- يجب أن يظهر: utf8mb4_unicode_ci
```

**3. الموظفون لا يظهرون في الحسابات**
```sql
-- السبب المحتمل: الحالة ليست 'نشط'
SELECT status FROM employees WHERE id = 1;
-- يجب أن تكون 'نشط'
```

**4. أخطاء المفاتيح الأجنبية**
```sql
-- تأكد من وجود السجل في الجدول الرئيسي
SELECT * FROM jobs WHERE id = 999;
-- إذا كان فارغاً، هناك مشكلة
```

---

## 📚 المراجع والموارد

- [MySQL Documentation](https://dev.mysql.com/doc/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [SQL Best Practices](https://www.sqlshack.com/)

---

## 🎉 الخلاصة

هذا النظام يوفر:
- ✅ حلاً متكاملاً لإدارة الرواتب
- ✅ أمان عالي للبيانات
- ✅ سهولة في الاستخدام والتوسع
- ✅ تقارير شاملة وسهلة الفهم
- ✅ توثيق شامل

**استمتع باستخدام النظام! 🚀**

---

*آخر تحديث: 2026-05-15*
