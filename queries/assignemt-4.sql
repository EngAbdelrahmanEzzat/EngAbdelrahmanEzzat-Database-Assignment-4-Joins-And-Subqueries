--Task-01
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

--Task 06