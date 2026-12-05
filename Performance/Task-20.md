# Task 20 — Developer A vs. Developer B
## 1. Same result?
Rows returned by A: 419,597   Rows returned by B: 419,597   How I proved they are identical: Using Except Operator Or Run Every Query Indevidually
## 2. Actual execution plans
![Developer A plan](screenshots/01-dev-a-actual-plan.png)
![Developer B plan](screenshots/02-dev-b-actual-plan.png)
## 3. Operators (every operator: what it does, why SQL Server chose it)

1. Enrollments

Index Scan (NonClustered): Enrollments (IX_Enrollment...)
 بيقرا عمود StudentId من كل صفوف جدول Enrollments (حوالي 2,038,870 صف). SQL Server اختاره لأن مفيش أي شرط على Enrollments، فلازم يقرا كل الصفوف، والـ index ده أصغر وأرخص من الجدول كله.

Stream Aggregate (Aggregate)
تنضيف سريع جوه كل thread
من 2 مليون لـ 670 ألف

Parallelism (Repartition Streams)
 بيعيد توزيع الصفوف على الـ threads حسب StudentId، عشان نفس الطالب يروح لنفس الـ thread. اختاره عشان التجميع اللي بعده يشتغل بالتوازي.

Hash Match (Aggregate)
 بيعمل جدول hash ويطلّع صف واحد بس لكل StudentId مختلف (ده اللي بيشيل التكرار نهائياً). اختاره لأن الداتا مش مترتبة، فالـ hash أسرع من الترتيب.
ده تنضيف نهاءي عشان يطلع ال distinct 
Bitmap (Bitmap Create)
 بيبني خريطة بتات (bitmap) بالـ StudentIds اللي ليها enrollments. اختاره عشان الجدول التاني يرمي الطلاب اللي ملهمش enrollments بدري قبل الـ join.

2. StudentProfiles

Index Scan (NonClustered): StudentProfiles (UQ_Studen...)
 بيقرا Id وStudentNumber لكل الطلاب (419,597 طالب). اختاره لأن الكويري محتاجة تفحص كل طالب، والـ index ده فيه العمودين المطلوبين فمش محتاج يروح للجدول.
 وكدا كا هو بيطلع ال id اصلا فريد 

Parallelism (Repartition Streams)
 بيعيد توزيع الطلاب على الـ threads. اختاره عشان الجدولين يتقسموا بنفس الطريقة وينفع الـ hash join يشتغل بالتوازي.

بعد ما الاتنين اتقابلوا

Hash Match (Inner Join)
 بيطابق كل طالب مع الـ StudentIds المميزة اللي جاية من Enrollments، ويطلّع بس الطلاب اللي ليهم enrollment. اختاره لأن الجدولين كبار وغير مترتبين، فالـ hash join هو الأنسب.

Parallelism (Gather Streams)
 بيجمّع نتيجة كل الـ threads في stream واحد. اختاره لأن النتيجة النهائية لازم ترجع للعميل كلها مع بعض.

## 4. Duplicate enrollments (where each plan removes them)
هما الاتنين نفس بعض والطريقه هي ان البلان عملت اول حاجه Stream aggregate وشالت المتشابه على حسب توزيع ال threads و ثانيا 
عملت HashMatch عليهم تاني عشان تضمن بقى ان اللي طالع هو فريد 
## 5. Seek / Scan / Sort / Aggregate (which ones, on which table)

Both plans have the same shape:

 Index Seek : No
 Index Scan : Yes  delivery.Enrollments (nonclustered index IX_Enrollment..., about 2,038,870 rows) 
 Index Scan : Yes  identity.StudentProfiles (nonclustered index UQ_Student..., 419,597 rows) 
 Table Scan : No
 Sort : No
 Aggregate : Yes  delivery.Enrollments: Stream Aggregate (per thread) then Hash Match (Aggregate) 

## 6. STATISTICS IO and TIME
![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)
![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)
## 7. Five runs after warm-up

| Run | Order  | A elapsed (ms) | B elapsed (ms) |
|-----|--------|----------------|----------------|
| 1   | A → B  | 3715           | 3319           |
| 2   | B → A  | 4741           | 3716           |
| 3   | A → B  | 7125           | 4104           |
| 4   | B → A  | 3416           | 3400           |
| 5   | A → B  | 9223           | 3396           |
| Avg |        | 5644.0         | 3587.0         |


## 8. Comparison

| Metric                    | Developer A (DISTINCT) | Developer B (EXISTS) |
|---------------------------|------------------------|----------------------|
| Returned rows             | 419,597                | 419,597              |
| Logical reads             | 21,076 (Enrollments 18,541 + StudentProfiles 2,343 + Workfile 192) | 21,076 (same) |
| Physical reads            | 0 | 0 |
| Average CPU time (ms)     | 5249.4               | 4823.4             |
| Average elapsed time (ms) | 5644.0              | 3587.0            |
| Main logical operators    | Index Scan, Aggregate, Inner Join, Repartition/Gather Streams | Same as A |
| Main physical operators   | Index Scan (NonClustered), Stream Aggregate, Hash Match (Aggregate), Hash Match (Inner Join), Parallelism | Same as A |
| Estimated subtree cost    | ___ (من Properties بتاع SELECT) | ___ (نفس القيمة غالباً) |
| Final conclusion          | Same plan as B. No real difference. | Same plan as A. No real difference. |

