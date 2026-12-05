-- Task 01
SELECT
    c.Code AS Code,
    c.Title AS Title,
    d.Name AS Department,
    c.CreditHours AS CreditHours,
    c.Price AS Price
FROM academic.Courses AS c
INNER JOIN academic.Departments AS d
    ON d.Id = c.DepartmentId
WHERE c.IsActive = 1
ORDER BY c.Price DESC,
         c.Code ASC;
--Task-02
SELECT
    d.Code   AS DeptCode,
    d.Name   AS Department,
    c.Code   AS CourseCode,
    ISNULL(c.Title, 'No Courses Available') AS Course
FROM academic.Departments d
LEFT JOIN academic.Courses c ON c.DepartmentId = d.Id
ORDER BY d.Name ASC,
         ISNULL(c.Title, 'No Courses Available') ASC;

-- Task-03
SELECT
    s.StudentNumber  AS StudentNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS FullName,
    u.Email AS Email,
    ISNULL(u.PhoneNumber, 'Not Provided') AS Phone,
    s.AdmissionDate AS Admitted,
    DATEDIFF(DAY, s.AdmissionDate, CAST(SYSUTCDATETIME() AS date)) AS DaysSinceAdmission,
    s.CurrentGpa AS Gpa
FROM [identity].StudentProfiles AS s
INNER JOIN [identity].Users AS u
    ON u.Id = s.UserId
ORDER BY s.AdmissionDate DESC,
         s.StudentNumber ASC;

-- Task 04
SELECT DISTINCT
    c.Code AS Code,
    c.Title AS Course,
    c.CreditHours AS CreditHours,
    c.Price AS Price         
FROM academic.Courses AS c
INNER JOIN delivery.Sections AS s
    ON s.CourseId = c.Id
INNER JOIN delivery.AcademicTerms AS t
    ON t.Id = s.TermId
LEFT JOIN content.CourseModules AS m
    ON m.CourseId = c.Id
WHERE c.IsActive = 1
  AND t.RegistrationStartDate <= CAST(SYSUTCDATETIME() AS date)
  AND t.RegistrationEndDate   >= CAST(SYSUTCDATETIME() AS date)
  AND m.Id IS NULL
ORDER BY c.CreditHours DESC,
         c.Title ASC;

-- Task 05
SELECT
    s.StudentNumber AS StudentNo,
    i.InvoiceNumber AS Invoice,
    i.TotalAmount AS Total,
    i.PaidAmount AS Paid,
    i.TotalAmount - i.PaidAmount AS Remaining,
    i.DueAtUtc AS DueUtc,
    DATEDIFF(DAY,
             CAST(SYSUTCDATETIME() AS date),
             CAST(i.DueAtUtc AS date))  AS DaysUntilDue
FROM [identity].StudentProfiles AS s
INNER JOIN finance.Invoices AS i
    ON i.StudentId = s.Id
WHERE i.TotalAmount > i.PaidAmount
ORDER BY Remaining DESC,
         Invoice ASC;

-- Task 06
SELECT
    i.InvoiceNumber AS Invoice,
    i.TotalAmount AS InvoiceTotal,
    ISNULL(p.Amount, 0) AS Payment,
    p.PaidAtUtc AS PaidAtUtc,
    CASE WHEN p.Id IS NULL
         THEN 'No Qualifying Payment'
         ELSE 'Payment Recorded'
    END AS Status
FROM finance.Invoices AS i
LEFT JOIN finance.Payments AS p
    ON p.InvoiceId = i.Id AND p.Amount >= 500
ORDER BY i.InvoiceNumber ASC,
         p.PaidAtUtc DESC;

-- Task 07
SELECT
    c.Title AS Course,
    c.Code + '-' + s.SectionCode AS Section,
    t.Name AS Term,
    s.Capacity AS Seats,
    DATEDIFF(DAY, t.StartDate, t.EndDate) AS TermLengthDays
FROM academic.Courses AS c
INNER JOIN delivery.Sections AS s ON s.CourseId = c.Id
INNER JOIN delivery.AcademicTerms AS t ON t.Id = s.TermId
WHERE c.IsActive = 1
ORDER BY t.StartDate DESC,
         c.Code + '-' + s.SectionCode ASC;

-- Task 08
SELECT
    s.StudentNumber AS StudentNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS FullName,
    se.SectionCode AS Section,
    e.EnrolledAtUtc AS EnrolledAtUtc,
    e.FinalScore AS FinalScore,
    CASE
        WHEN e.FinalGrade IS NULL THEN 'Pending'
        ELSE e.FinalGrade
    END                                     AS Grade
FROM [identity].Users AS u
INNER JOIN [identity].StudentProfiles AS s ON s.UserId = u.Id
INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id
INNER JOIN delivery.Sections AS se ON se.Id = e.SectionId
ORDER BY e.FinalScore DESC,
         s.StudentNumber ASC;

-- Task 09
SELECT
    c.Title AS Course,
    cm.Title AS Module,
    l.Title AS Lesson,
    ISNULL(l.EstimatedMinutes, 0) AS Minutes,
    CASE
        WHEN cm.Id IS NULL THEN 'Module Missing'
        WHEN l.Id IS NULL THEN 'Lesson Missing'
        WHEN l.IsPublished = 1 THEN 'Ready'
        ELSE 'Draft'
    END AS Status
FROM academic.Courses AS c
LEFT JOIN content.CourseModules AS cm ON cm.CourseId = c.Id
LEFT JOIN content.Lessons AS l ON l.ModuleId = cm.Id
ORDER BY c.Title ASC,
         cm.SortOrder ASC,
         l.SortOrder ASC;

-- Task 10
SELECT
    ip.EmployeeNumber  AS EmployeeNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS Instructor,
    ip.AcademicTitle AS Title,
    c.Title AS Course,
    s.SectionCode AS Section,
    DATEDIFF(MONTH, ip.HireDate, CAST(SYSUTCDATETIME() AS date)) AS MonthsOfService,
    CASE WHEN si.IsPrimary = 1 THEN 'Lead Instructor'
         ELSE 'Supporting Instructor'
    END AS Responsibility
FROM [identity].Users AS u
INNER JOIN [identity].InstructorProfiles AS ip
    ON ip.UserId = u.Id
INNER JOIN delivery.SectionInstructors AS si
    ON si.InstructorId = ip.Id
INNER JOIN delivery.Sections AS s
    ON s.Id = si.SectionId
INNER JOIN academic.Courses AS c
    ON c.Id = s.CourseId
ORDER BY ip.HireDate ASC,
         CONCAT(u.FirstName, ' ', u.LastName) ASC;


-- Task 11
SELECT
    sp.StudentNumber AS StudentNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS Name,
    c.Code AS Code,
    c.Title AS Course,
    s.SectionCode AS Section,
    c.PassingScore AS PassMark,
    e.FinalScore AS Score,
    e.FinalScore - c.PassingScore AS Difference,
    CASE
        WHEN e.FinalScore IS NULL THEN 'Pending'
        WHEN e.FinalScore - c.PassingScore >= 0 THEN 'Passed'
        ELSE 'Failed'
    END AS Result
FROM [identity].Users AS u
INNER JOIN [identity].StudentProfiles AS sp ON sp.UserId = u.Id
INNER JOIN delivery.Enrollments AS e ON e.StudentId = sp.Id
INNER JOIN delivery.Sections AS s  ON s.Id = e.SectionId
INNER JOIN academic.Courses AS c ON c.Id = s.CourseId
ORDER BY c.Title ASC,
         e.FinalScore DESC;

-- Task 12
SELECT
    c.Title AS Course,
    s.SectionCode AS Section,
    s.Capacity AS Capacity,
    COUNT(e.Id) AS SeatsTaken,
    s.Capacity - COUNT(e.Id) AS SeatsLeft,
   (100.0 * COUNT(e.Id) / NULLIF(s.Capacity, 0)) AS OccupancyPct
FROM delivery.Sections AS s
INNER JOIN academic.Courses AS c ON c.Id = s.CourseId
INNER JOIN delivery.Enrollments AS e ON e.SectionId = s.Id
INNER JOIN ref.EnrollmentStatuses AS st ON st.Id = e.EnrollmentStatusId
WHERE c.IsActive = 1
  AND st.CountsTowardCapacity = 1
GROUP BY c.Title, s.SectionCode, s.Capacity, s.Id
HAVING COUNT(e.Id) >= 20
ORDER BY OccupancyPct DESC,
         s.SectionCode ASC;



-- Task 13
SELECT
    c.Code AS Code,
    c.Title  AS Course,
    COUNT(*) AS Graded,
    MAX(e.FinalScore) AS Highest,
    MIN(e.FinalScore) AS Lowest,
    AVG(e.FinalScore) AS Average,
    COUNT(CASE WHEN e.FinalScore >= c.PassingScore THEN 1 END) AS Passed,
    COUNT(CASE WHEN e.FinalScore <  c.PassingScore THEN 1 END) AS Failed
FROM academic.Courses AS c
INNER JOIN delivery.Sections AS s ON s.CourseId = c.Id
INNER JOIN delivery.Enrollments AS e ON e.SectionId = s.Id
WHERE c.IsActive = 1
  AND e.FinalScore IS NOT NULL
GROUP BY c.Code, c.Title
HAVING COUNT(*) >= 10 AND AVG(e.FinalScore) >= 85
ORDER BY AVG(e.FinalScore) DESC,
         c.Code ASC;

-- Task 14
SELECT
    YEAR(e.EnrolledAtUtc) AS Year,
    MONTH(e.EnrolledAtUtc) AS MonthNumber,
    DATENAME(MONTH, e.EnrolledAtUtc) AS Month,
    COUNT(*) AS Enrollments,
    COUNT(DISTINCT e.StudentId) AS Students,
    COUNT(DISTINCT c.Id) AS Courses
FROM delivery.Enrollments AS e
INNER JOIN delivery.Sections AS s ON s.Id = e.SectionId
INNER JOIN academic.Courses AS c ON c.Id = s.CourseId
WHERE e.EnrolledAtUtc >= DATEFROMPARTS(YEAR(SYSUTCDATETIME()), 1, 1)
  AND e.EnrolledAtUtc <  DATEFROMPARTS(YEAR(SYSUTCDATETIME()) + 1, 1, 1)
GROUP BY YEAR(e.EnrolledAtUtc),
         MONTH(e.EnrolledAtUtc),
         DATENAME(MONTH, e.EnrolledAtUtc)
HAVING COUNT(*) >= 20
ORDER BY YEAR(e.EnrolledAtUtc) ASC,
         MONTH(e.EnrolledAtUtc) ASC;

-- Task 15
SELECT
    c.Code AS Code,
    c.Title AS Title,
    c.Price AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND c.Price >
  (
      SELECT AVG(c2.Price)
      FROM academic.Courses AS c2
      WHERE c2.IsActive = 1
  )
ORDER BY c.Price DESC,
         c.Code ASC;


--Task 16
SELECT
    c1.Code          AS Code,
    c1.Title         AS Course,
    c1.CreditHours   AS CreditHours,
    c1.Price         AS Price
FROM academic.Courses AS c1
WHERE c1.IsActive = 1
  AND c1.CreditHours IN
  (
      SELECT DISTINCT TOP (2) c2.CreditHours
      FROM academic.Courses AS c2
      WHERE c2.IsActive = 1
      ORDER BY c2.CreditHours DESC
  )
ORDER BY c1.CreditHours DESC,
         c1.Price DESC,
         c1.Code ASC;
-- Task 17
SELECT
    c1.Code  AS Code,
    c1.Title AS Course,
    c1.CreditHours AS CreditHours,
    c1.Price AS Price
FROM academic.Courses AS c1
WHERE c1.IsActive = 1
  AND c1.Price =
  (
      SELECT MAX(c2.Price)
      FROM academic.Courses AS c2
      WHERE c2.IsActive = 1
        AND c2.Price <
        (
            SELECT MAX(c3.Price)
            FROM academic.Courses AS c3
            WHERE c3.IsActive = 1
        )
  )
ORDER BY c1.CreditHours DESC,
         c1.Title ASC,
         c1.Code ASC;
-- Task 18
SELECT
    d.Name AS Department,
    c.Code AS Code,
    c.Title AS Course,
    c.Price AS Price
FROM academic.Courses AS c
INNER JOIN academic.Departments AS d ON d.Id = c.DepartmentId
WHERE c.IsActive = 1
  AND c.Price =
  (
      SELECT MAX(c2.Price)
      FROM academic.Courses AS c2
      WHERE c2.IsActive = 1
       AND c2.DepartmentId = c.DepartmentId
  )
ORDER BY d.Name ASC,
         c.Title ASC,
         c.Code ASC;

--Task 19
SELECT
    d.Name AS Department,
    COUNT(*) AS GradedCourses,
    AVG(ca.CourseAvg)  AS DepartmentAverage
FROM
(
    SELECT
        c.Id AS CourseId,
        c.DepartmentId AS DepartmentId,
        AVG(e.FinalScore) AS CourseAvg
    FROM delivery.Enrollments AS e
    INNER JOIN delivery.Sections AS s ON s.Id = e.SectionId
    INNER JOIN academic.Courses AS c ON c.Id = s.CourseId
    WHERE e.FinalScore IS NOT NULL
    GROUP BY c.Id, c.DepartmentId
) AS ca
INNER JOIN academic.Departments AS d ON d.Id = ca.DepartmentId
GROUP BY d.Id, d.Name
ORDER BY AVG(ca.CourseAvg) DESC,
         d.Name ASC;
--Task 20
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT DISTINCT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id



SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id);



