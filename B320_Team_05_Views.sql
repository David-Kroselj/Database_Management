/*
    
    Developers: David Kroselj, Zach Sellers
    Course: B320
    Project: Final
    Semester: Fall

*/


-------------------- View Drops -----------------------

DROP VIEW IF EXISTS
    dbo.v1_Transcript,
    dbo.v2_Completion_Report,
    dbo.v3_Student_Progress_Report,
    dbo.v4_Course_Report, 
    dbo.v5_Student_GPA_Report,
    dbo.v5_Student_Academic_Probation,
    dbo.v6_Student_Academic_Improvement, 
    dbo.v7_Program_Dashboard, 
    dbo.v8_Student_Repeating_Courses_Report,
    dbo.v9_Top_Bottom_Courses_GPA,
    dbo.v10_Classroom_Usage_Report,
    dbo.v11_Instructor_Load_By_Semester,
    dbo.v12_Student_GPA_Drop, 
    dbo.v13_Student_Top_GPA_Report,
    dbo.v14_Advisor_Load_By_Semester;
    GO


------------------------------ Back-End Queries For Views ---------------------------------

-- Start Query 1

CREATE VIEW [v1_Transcript] AS
SELECT Terms.Term_Name, Courses.Course_Number,
       Courses.Course_Title_Short, Enrollments.Grade,
       Persons.Person_ID
FROM Enrollments
JOIN Course_Offerings ON Enrollments.Course_Offering_ID = Course_Offerings.Course_Offering_ID
JOIN Courses ON Course_Offerings.Course_ID = Courses.Course_ID
JOIN Terms ON Course_Offerings.Term_ID = Terms.Term_ID
JOIN Persons ON Enrollments.Person_ID = Persons.Person_ID;
GO

-- END Query 1

/* - - - - - - - - - - - - - - - - BUFFER COMMENT - - - - - - - - - - - - - - - - */

-- Start Query 2

CREATE VIEW [v2_Completion_Report] AS
WITH Student_Credit_Totals AS (
    SELECT
        Enrollments.Person_ID,
        SUM(Enrollments.Student_Credits) AS Total_Student_Credits
    FROM Enrollments
    GROUP BY Enrollments.Person_ID
)
SELECT
    Majors.Major_ID,
    Majors.Major_Name,
    CASE
        WHEN Student_Credit_Totals.Total_Student_Credits BETWEEN 0 AND 30 THEN 'Freshman'
        WHEN Student_Credit_Totals.Total_Student_Credits BETWEEN 31 AND 60 THEN 'Sophomore'
        WHEN Student_Credit_Totals.Total_Student_Credits BETWEEN 61 AND 90 THEN 'Junior'
        WHEN Student_Credit_Totals.Total_Student_Credits BETWEEN 91 AND 120 THEN 'Senior'
        WHEN Student_Credit_Totals.Total_Student_Credits > 120 THEN 'Alumni'
        ELSE 'Other'
    END AS Classification,
    COUNT(DISTINCT Persons.Person_ID) AS Student_Count
FROM Student_Credit_Totals
JOIN Persons
     ON Student_Credit_Totals.Person_ID = Persons.Person_ID
JOIN Students
     ON Persons.Person_ID = Students.Person_ID
JOIN Major_Student_Bridge
     ON Students.Student_ID = Major_Student_Bridge.Student_ID
JOIN Majors
     ON Major_Student_Bridge.Major_ID = Majors.Major_ID
GROUP BY
    Majors.Major_ID,
    Majors.Major_Name,
    CASE
        WHEN Student_Credit_Totals.Total_Student_Credits BETWEEN 0 AND 30 THEN 'Freshman'
        WHEN Student_Credit_Totals.Total_Student_Credits BETWEEN 31 AND 60 THEN 'Sophomore'
        WHEN Student_Credit_Totals.Total_Student_Credits BETWEEN 61 AND 90 THEN 'Junior'
        WHEN Student_Credit_Totals.Total_Student_Credits BETWEEN 91 AND 120 THEN 'Senior'
        WHEN Student_Credit_Totals.Total_Student_Credits > 120 THEN 'Alumni'
        ELSE 'Other'
    END;
GO

-- END Query 2


/* - - - - - - - - - - - - - - - - BUFFER COMMENT - - - - - - - - - - - - - - - - */


-- Start Query 3

CREATE VIEW [v3_Student_Progress_Report] AS
WITH Student_Credit_Totals AS (
    SELECT
        Person_ID,
        SUM(Student_Credits) AS Total_Student_Credits
    FROM Enrollments
    GROUP BY Person_ID
),
Semester_Enrollments AS (
    SELECT
        Enrollments.Person_ID,
        Course_Offerings.Term_ID,
        COUNT(*) AS Total_Courses,
        SUM(CASE WHEN Enrollments.Grade IN ('A+','A','A-','B+','B','B-','C+','C') THEN 1 ELSE 0 END) AS Passed_Courses
    FROM Enrollments
    JOIN Course_Offerings ON Enrollments.Course_Offering_ID = Course_Offerings.Course_Offering_ID
    GROUP BY Enrollments.Person_ID, Course_Offerings.Term_ID
)
SELECT
    Terms.Term_ID, Terms.Term_Name, Students.Student_ID,
    Persons.Person_ID, Persons.Person_First_Name, Persons.Person_Last_Name,
    Majors.Major_ID, Majors.Major_Name, Student_Credit_Totals.Total_Student_Credits,
    CASE
        WHEN Student_Credit_Totals.Total_Student_Credits BETWEEN 0 AND 30 THEN 'Freshman'
        WHEN Student_Credit_Totals.Total_Student_Credits BETWEEN 31 AND 60 THEN 'Sophomore'
        WHEN Student_Credit_Totals.Total_Student_Credits BETWEEN 61 AND 90 THEN 'Junior'
        WHEN Student_Credit_Totals.Total_Student_Credits BETWEEN 91 AND 120 THEN 'Senior'
        WHEN Student_Credit_Totals.Total_Student_Credits > 120 THEN 'Alumni'
        ELSE 'Other'
    END AS Classification
FROM Semester_Enrollments
JOIN Student_Credit_Totals ON Semester_Enrollments.Person_ID = Student_Credit_Totals.Person_ID
JOIN Persons ON Semester_Enrollments.Person_ID = Persons.Person_ID
JOIN Students ON Persons.Person_ID = Students.Person_ID
LEFT JOIN Major_Student_Bridge ON Students.Student_ID = Major_Student_Bridge.Student_ID
LEFT JOIN Majors ON Major_Student_Bridge.Major_ID = Majors.Major_ID
JOIN Terms ON Semester_Enrollments.Term_ID = Terms.Term_ID
WHERE Semester_Enrollments.Total_Courses = Semester_Enrollments.Passed_Courses;
GO

-- END Query 3



/* - - - - - - - - - - - - - - - - BUFFER COMMENT - - - - - - - - - - - - - - - - */


-- Start Query 4

CREATE VIEW [v4_Course_Report] AS
SELECT 
    Subjects.Subject_Code, Courses.Course_Number, Courses.Course_Title_Short,
    COUNT(DISTINCT CASE 
        WHEN Enrollments.Grade IN ('A', 'A-', 'A+', 'B+', 'B', 'B-', 'C+', 'C') 
        THEN Enrollments.Person_ID 
    END) AS Students_Who_Passed,
    COUNT(DISTINCT CASE 
        WHEN Enrollments.Grade IN ('F', 'D', 'D+', 'D-') 
        THEN Enrollments.Person_ID 
    END) AS Students_Who_Failed,
    CASE 
        WHEN COUNT(DISTINCT Enrollments.Person_ID) > 0 
        THEN CAST(COUNT(DISTINCT CASE 
            WHEN Enrollments.Grade IN ('A', 'A-', 'A+', 'B+', 'B', 'B-', 'C+', 'C') 
            THEN Enrollments.Person_ID 
        END) AS FLOAT) / COUNT(DISTINCT Enrollments.Person_ID) * 100
        ELSE 0 
    END AS Pass_Rate_Percentage
FROM Course_Offerings
INNER JOIN Courses ON Course_Offerings.Course_ID = Courses.Course_ID
INNER JOIN Subjects ON Courses.Subject_ID = Subjects.Subject_ID
INNER JOIN Terms ON Course_Offerings.Term_ID = Terms.Term_ID
INNER JOIN Enrollments ON Course_Offerings.Course_Offering_ID = Enrollments.Course_Offering_ID
INNER JOIN Students ON Enrollments.Person_ID = Students.Person_ID
INNER JOIN Major_Student_Bridge ON Students.Student_ID = Major_Student_Bridge.Student_ID
WHERE 
    Subjects.Department_ID IN (7, 8)
    AND Terms.Term_ID IN (103, 104, 105)
    AND Major_Student_Bridge.Major_ID IN (9, 21)
GROUP BY 
    Subjects.Subject_Code, Courses.Course_Number, Courses.Course_Title_Short;
GO

-- END Query 4

/* - - - - - - - - - - - - - - - - BUFFER COMMENT - - - - - - - - - - - - - - - - */

-- Start Query 5

CREATE VIEW [v5_Student_GPA_Report] AS
SELECT Majors.Major_ID,
       GPA.Term_ID,
       CASE 
           WHEN GPA.Avg_Grade = 4.0 THEN 'A'
           WHEN GPA.Avg_Grade >= 3.5 THEN 'B+'
           WHEN GPA.Avg_Grade >= 3.0 THEN 'B'
           WHEN GPA.Avg_Grade >= 2.5 THEN 'C+'
           WHEN GPA.Avg_Grade >= 2.0 THEN 'C'
           WHEN GPA.Avg_Grade >= 1.5 THEN 'D+'
           WHEN GPA.Avg_Grade >= 1.0 THEN 'D'
           ELSE 'F'
       END AS GPA_Range,
       COUNT(DISTINCT GPA.Person_ID) AS Student_Count
FROM (
    SELECT Enrollments.Person_ID,
           Course_Offerings.Term_ID,
           AVG(
               CASE Enrollments.Grade
                   WHEN 'A'  THEN 4.0
                   WHEN 'B+' THEN 3.5
                   WHEN 'B'  THEN 3.0
                   WHEN 'C+' THEN 2.5
                   WHEN 'C'  THEN 2.0
                   WHEN 'D+' THEN 1.5
                   WHEN 'D'  THEN 1.0
                   WHEN 'F'  THEN 0.0
               END
           ) AS Avg_Grade,
           SUM(Enrollments.Student_Credits) AS Total_Credits
    FROM Enrollments
    JOIN Course_Offerings ON Enrollments.Course_Offering_ID = Course_Offerings.Course_Offering_ID
    GROUP BY Enrollments.Person_ID, Course_Offerings.Term_ID
    ) GPA
JOIN Persons ON GPA.Person_ID = Persons.Person_ID
JOIN Students ON Persons.Person_ID = Students.Person_ID
JOIN Major_Student_Bridge ON Students.Student_ID = Major_Student_Bridge.Student_ID
JOIN Majors ON Major_Student_Bridge.Major_ID = Majors.Major_ID
WHERE GPA.Avg_Grade IS NOT NULL
  AND GPA.Total_Credits <= 120   
GROUP BY Majors.Major_ID,
         GPA.Term_ID,
         CASE 
             WHEN GPA.Avg_Grade = 4.0 THEN 'A'
             WHEN GPA.Avg_Grade >= 3.5 THEN 'B+'
             WHEN GPA.Avg_Grade >= 3.0 THEN 'B'
             WHEN GPA.Avg_Grade >= 2.5 THEN 'C+'
             WHEN GPA.Avg_Grade >= 2.0 THEN 'C'
             WHEN GPA.Avg_Grade >= 1.5 THEN 'D+'
             WHEN GPA.Avg_Grade >= 1.0 THEN 'D'
             ELSE 'F'
         END;
GO
-- END Query 5


/* - - - - - - - - - - - - - - - - BUFFER COMMENT - - - - - - - - - - - - - - - - */


-- Start Query 6

CREATE VIEW [v5_Student_Academic_Probation] AS
WITH GPA_Per_Term AS (
    SELECT
        Enrollments.Person_ID,
        Course_Offerings.Term_ID,
        AVG(
            CASE Enrollments.Grade
                WHEN 'A'  THEN 4.0
                WHEN 'B+' THEN 3.5
                WHEN 'B'  THEN 3.0
                WHEN 'C+' THEN 2.5
                WHEN 'C'  THEN 2.0
                WHEN 'D+' THEN 1.5
                WHEN 'D'  THEN 1.0
                WHEN 'F'  THEN 0.0
            END
        ) AS Avg_Grade,
        SUM(Enrollments.Student_Credits) AS Total_Credits
    FROM Enrollments
    JOIN Course_Offerings
        ON Enrollments.Course_Offering_ID = Course_Offerings.Course_Offering_ID
    GROUP BY
        Enrollments.Person_ID, Course_Offerings.Term_ID
)

SELECT
    Students.Student_ID, Major_Student_Bridge.Major_ID,
    GPA_Per_Term_Current.Term_ID AS Probation_Term
FROM GPA_Per_Term AS GPA_Per_Term_Prior
JOIN GPA_Per_Term AS GPA_Per_Term_Current
    ON GPA_Per_Term_Prior.Person_ID = GPA_Per_Term_Current.Person_ID
JOIN Persons
    ON GPA_Per_Term_Current.Person_ID = Persons.Person_ID
JOIN Students
    ON Persons.Person_ID = Students.Person_ID
JOIN Major_Student_Bridge
    ON Students.Student_ID = Major_Student_Bridge.Student_ID
JOIN Majors
    ON Major_Student_Bridge.Major_ID = Majors.Major_ID
WHERE GPA_Per_Term_Prior.Term_ID = 100
  AND GPA_Per_Term_Current.Term_ID = 103
  AND Major_Student_Bridge.Major_ID = 9
  AND GPA_Per_Term_Prior.Avg_Grade < 2.0
  AND GPA_Per_Term_Prior.Total_Credits <= 120;  
GO

-- END Query 6


/* - - - - - - - - - - - - - - - - BUFFER COMMENT - - - - - - - - - - - - - - - - */


-- Start Query 7

CREATE VIEW [v6_Student_Academic_Improvement] AS
WITH GPA_Per_Term AS (
    SELECT Enrollments.Person_ID, Course_Offerings.Term_ID,
        AVG(
           CASE Enrollments.Grade
               WHEN 'A'  THEN 4.0
               WHEN 'B+' THEN 3.5
               WHEN 'B'  THEN 3.0
               WHEN 'C+' THEN 2.5
               WHEN 'C'  THEN 2.0
               WHEN 'D+' THEN 1.5
               WHEN 'D'  THEN 1.0
               WHEN 'F'  THEN 0.0
               END
            ) AS Avg_Grade,
         SUM(Enrollments.Student_Credits) AS Total_Credits
    FROM Enrollments
    JOIN Course_Offerings ON Enrollments.Course_Offering_ID = Course_Offerings.Course_Offering_ID
    GROUP BY Enrollments.Person_ID, Course_Offerings.Term_ID
)
SELECT Students.Student_ID,
       Major_Student_Bridge.Major_ID, GPA_Per_Term.Term_ID
FROM GPA_Per_Term
JOIN GPA_Per_Term AS GPA_Prior
     ON GPA_Per_Term.Person_ID = GPA_Prior.Person_ID
JOIN Persons ON GPA_Per_Term.Person_ID = Persons.Person_ID
JOIN Students ON Persons.Person_ID = Students.Person_ID
JOIN Major_Student_Bridge ON Students.Student_ID = Major_Student_Bridge.Student_ID
JOIN Majors ON Major_Student_Bridge.Major_ID = Majors.Major_ID
WHERE GPA_Prior.Avg_Grade < 2.0          
  AND GPA_Per_Term.Avg_Grade >= 2.0     
  AND GPA_Prior.Total_Credits <= 120    
  AND GPA_Per_Term.Total_Credits <= 120;
GO

-- END Query 7 


/* - - - - - - - - - - - - - - - - BUFFER COMMENT - - - - - - - - - - - - - - - - */


-- Start Query 8 

CREATE VIEW [v7_Program_Dashboard] AS
WITH StudentTermData AS (
    SELECT 
        Students.Student_ID, Students.Person_ID,
        Major_Student_Bridge.Major_ID, Course_Offerings.Term_ID,
        Terms.End_Date, Enrollments.Student_Credits,
        CASE Enrollments.Grade
            WHEN 'A' THEN 4.0
            WHEN 'B+' THEN 3.5
            WHEN 'B' THEN 3.0
            WHEN 'C+' THEN 2.5
            WHEN 'C' THEN 2.0
            WHEN 'D+' THEN 1.5
            WHEN 'D' THEN 1.0
            WHEN 'F' THEN 0.0
            ELSE 0.0
        END AS Grade_Points
    FROM Students
    INNER JOIN Major_Student_Bridge ON Students.Student_ID = Major_Student_Bridge.Student_ID
    INNER JOIN Enrollments ON Students.Person_ID = Enrollments.Person_ID
    INNER JOIN Course_Offerings ON Enrollments.Course_Offering_ID = Course_Offerings.Course_Offering_ID
    INNER JOIN Terms ON Course_Offerings.Term_ID = Terms.Term_ID
),
StudentCumulative AS (
    SELECT 
        STD1.Student_ID,
        STD1.Major_ID,
        STD1.Term_ID,
        SUM(STD2.Student_Credits) AS Total_Credits,
        SUM(STD2.Student_Credits * STD2.Grade_Points) AS Total_Grade_Points
    FROM StudentTermData STD1
    INNER JOIN StudentTermData STD2 
        ON STD1.Student_ID = STD2.Student_ID 
        AND STD1.Major_ID = STD2.Major_ID
        AND STD2.End_Date <= STD1.End_Date
    GROUP BY STD1.Student_ID, STD1.Major_ID, STD1.Term_ID
)
SELECT 
    Terms.Term_ID, Terms.Term_Name, Majors.Major_Name,
    COUNT(DISTINCT StudentCumulative.Student_ID) AS Number_of_Students,
    CAST(AVG(StudentCumulative.Total_Grade_Points / NULLIF(StudentCumulative.Total_Credits, 0)) AS DECIMAL(4,2)) AS Overall_GPA,
    SUM(CASE WHEN (StudentCumulative.Total_Grade_Points / NULLIF(StudentCumulative.Total_Credits, 0)) < 0.5 THEN 1 ELSE 0 END) AS Students_on_Probation,
    SUM(CASE WHEN StudentCumulative.Total_Credits >= 120 THEN 1 ELSE 0 END) AS Students_Graduating
FROM StudentCumulative
INNER JOIN Terms ON StudentCumulative.Term_ID = Terms.Term_ID
INNER JOIN Majors ON StudentCumulative.Major_ID = Majors.Major_ID
GROUP BY Terms.Term_ID, Terms.Term_Name, Majors.Major_Name;
GO

-- END Query 8


/* - - - - - - - - - - - - - - - - BUFFER COMMENT - - - - - - - - - - - - - - - - */


-- Start Query 9

CREATE VIEW [v8_Student_Repeating_Courses_Report] AS
SELECT Enrollments.Person_ID, Students.Student_ID,
       Major_Student_Bridge.Major_ID, Courses.Course_ID,
       Courses.Course_Title_Short, Course_Offerings.Term_ID,
       CASE 
           WHEN Enrollments.Grade IS NULL OR Enrollments.Grade = '' THEN 'in progress'
           ELSE Enrollments.Grade
       END AS Grade
FROM Enrollments
JOIN Students ON Enrollments.Person_ID = Students.Person_ID
JOIN Major_Student_Bridge ON Students.Student_ID = Major_Student_Bridge.Student_ID
JOIN Course_Offerings ON Enrollments.Course_Offering_ID = Course_Offerings.Course_Offering_ID
JOIN Courses ON Course_Offerings.Course_ID = Courses.Course_ID
WHERE Enrollments.Person_ID IN (
    SELECT Enrollments.Person_ID
    FROM Enrollments
    GROUP BY Enrollments.Person_ID, Enrollments.Course_Offering_ID
    HAVING COUNT(Enrollments.Course_Offering_ID) > 1
);
GO

-- END Query 9


/* - - - - - - - - - - - - - - - - BUFFER COMMENT - - - - - - - - - - - - - - - - */


-- Start Query 10

CREATE VIEW [v9_Top_Bottom_Courses_GPA] AS
SELECT Courses.Course_ID, Courses.Course_Title_Short,
       Subjects.Subject_ID, Departments.Department_ID,
       AVG(
           CASE 
               WHEN Enrollments.Grade = 'A'  THEN 4.0
               WHEN Enrollments.Grade = 'B+' THEN 3.5
               WHEN Enrollments.Grade = 'B'  THEN 3.0
               WHEN Enrollments.Grade = 'C+' THEN 2.5
               WHEN Enrollments.Grade = 'C'  THEN 2.0
               WHEN Enrollments.Grade = 'D+' THEN 1.5
               WHEN Enrollments.Grade = 'D'  THEN 1.0
               WHEN Enrollments.Grade = 'F'  THEN 0.0
               ELSE NULL
           END
       ) AS Avg_GPA
FROM Enrollments
JOIN Course_Offerings
  ON Enrollments.Course_Offering_ID = Course_Offerings.Course_Offering_ID
JOIN Courses
  ON Course_Offerings.Course_ID = Courses.Course_ID
JOIN Subjects
  ON Courses.Subject_ID = Subjects.Subject_ID
JOIN Departments
  ON Subjects.Department_ID = Departments.Department_ID
WHERE Departments.Department_ID = 8
GROUP BY Courses.Course_ID, Courses.Course_Title_Short, Subjects.Subject_ID, Departments.Department_ID;
GO

-- END Query 10


/* - - - - - - - - - - - - - - - - BUFFER COMMENT - - - - - - - - - - - - - - - - */

-- Start Query 11

CREATE VIEW [v10_Classroom_Usage_Report] AS
SELECT Locations.Location_ID, Locations.Building_Name,
       Locations.Room_Number, Terms.Term_Name,
       COUNT(Course_Offerings.Course_Offering_ID) AS Num_Classes
FROM Course_Offerings
JOIN Locations
  ON Course_Offerings.Location_ID = Locations.Location_ID
JOIN Terms
  ON Course_Offerings.Term_ID = Terms.Term_ID
GROUP BY Locations.Location_ID, Locations.Building_Name,
         Locations.Room_Number, Terms.Term_Name;
GO

-- END Query 11


/* - - - - - - - - - - - - - - - - BUFFER COMMENT - - - - - - - - - - - - - - - - */


-- Start Query 12

CREATE VIEW [v11_Instructor_Load_By_Semester] AS
SELECT Persons.Person_ID,
       Persons.Person_First_Name,
       Persons.Person_Last_Name,
       COUNT(DISTINCT Course_Offerings.Course_Offering_ID) AS Num_Courses,
       SUM(Course_Offerings.Actual_Enrollment) AS Num_Students
FROM Course_Instructors
JOIN Persons
  ON Course_Instructors.Person_ID = Persons.Person_ID
JOIN Course_Offerings
  ON Course_Instructors.Course_Offering_ID = Course_Offerings.Course_Offering_ID
JOIN Courses
  ON Course_Offerings.Course_ID = Courses.Course_ID
JOIN Subjects
  ON Courses.Subject_ID = Subjects.Subject_ID
JOIN Departments
  ON Subjects.Department_ID = Departments.Department_ID
WHERE Departments.Department_ID IN (7, 8)
GROUP BY Persons.Person_ID,
         Persons.Person_First_Name,
         Persons.Person_Last_Name;
GO 

-- END Query 12


/* - - - - - - - - - - - - - - - - BUFFER COMMENT - - - - - - - - - - - - - - - - */


-- Start Query 13

CREATE VIEW [v12_Student_GPA_Drop] AS
WITH Fall_GPA AS (
    SELECT Students.Student_ID,
           Persons.Person_First_Name,
           Persons.Person_Last_Name,
           AVG(
               CASE 
                   WHEN Enrollments.Grade = 'A'  THEN 4.0
                   WHEN Enrollments.Grade = 'B+' THEN 3.5
                   WHEN Enrollments.Grade = 'B'  THEN 3.0
                   WHEN Enrollments.Grade = 'C+' THEN 2.5
                   WHEN Enrollments.Grade = 'C'  THEN 2.0
                   WHEN Enrollments.Grade = 'D+' THEN 1.5
                   WHEN Enrollments.Grade = 'D'  THEN 1.0
                   WHEN Enrollments.Grade = 'F'  THEN 0.0
                   ELSE NULL
               END
           ) AS GPA_Fall2024
    FROM Enrollments
    JOIN Students ON Enrollments.Person_ID = Students.Person_ID
    JOIN Persons ON Students.Person_ID = Persons.Person_ID
    JOIN Course_Offerings ON Enrollments.Course_Offering_ID = Course_Offerings.Course_Offering_ID
    WHERE Course_Offerings.Term_ID = 106
    GROUP BY Students.Student_ID, Persons.Person_First_Name, Persons.Person_Last_Name
),
Spring_GPA AS (
    SELECT Students.Student_ID,
           AVG(
               CASE 
                   WHEN Enrollments.Grade = 'A'  THEN 4.0
                   WHEN Enrollments.Grade = 'B+' THEN 3.5
                   WHEN Enrollments.Grade = 'B'  THEN 3.0
                   WHEN Enrollments.Grade = 'C+' THEN 2.5
                   WHEN Enrollments.Grade = 'C'  THEN 2.0
                   WHEN Enrollments.Grade = 'D+' THEN 1.5
                   WHEN Enrollments.Grade = 'D'  THEN 1.0
                   WHEN Enrollments.Grade = 'F'  THEN 0.0
                   ELSE NULL
               END
           ) AS GPA_Spring2025
    FROM Enrollments
    JOIN Students ON Enrollments.Person_ID = Students.Person_ID
    JOIN Course_Offerings ON Enrollments.Course_Offering_ID = Course_Offerings.Course_Offering_ID
    WHERE Course_Offerings.Term_ID = 108
    GROUP BY Students.Student_ID
)
SELECT Fall_GPA.Student_ID,
       Fall_GPA.Person_First_Name,
       Fall_GPA.Person_Last_Name,
       Fall_GPA.GPA_Fall2024,
       Spring_GPA.GPA_Spring2025,
       (Fall_GPA.GPA_Fall2024 - Spring_GPA.GPA_Spring2025) AS GPA_Drop
FROM Fall_GPA
JOIN Spring_GPA ON Fall_GPA.Student_ID = Spring_GPA.Student_ID
WHERE Spring_GPA.GPA_Spring2025 < Fall_GPA.GPA_Fall2024;
GO

-- END Query 13


/* - - - - - - - - - - - - - - - - BUFFER COMMENT - - - - - - - - - - - - - - - - */


-- Start Query 14

CREATE VIEW [v13_Student_Top_GPA_Report] AS
WITH GPA_Per_Student AS (
    SELECT Students.Student_ID, Persons.Person_First_Name,
           Persons.Person_Last_Name, Course_Offerings.Term_ID,
           AVG(
               CASE 
                   WHEN Enrollments.Grade = 'A'  THEN 4.0
                   WHEN Enrollments.Grade = 'B+' THEN 3.5
                   WHEN Enrollments.Grade = 'B'  THEN 3.0
                   WHEN Enrollments.Grade = 'C+' THEN 2.5
                   WHEN Enrollments.Grade = 'C'  THEN 2.0
                   WHEN Enrollments.Grade = 'D+' THEN 1.5
                   WHEN Enrollments.Grade = 'D'  THEN 1.0
                   WHEN Enrollments.Grade = 'F'  THEN 0.0
                   ELSE NULL
               END
           ) AS GPA,
           MIN(
               CASE 
                   WHEN Enrollments.Grade = 'A'  THEN 4.0
                   WHEN Enrollments.Grade = 'B+' THEN 3.5
                   WHEN Enrollments.Grade = 'B'  THEN 3.0
                   WHEN Enrollments.Grade = 'C+' THEN 2.5
                   WHEN Enrollments.Grade = 'C'  THEN 2.0
                   WHEN Enrollments.Grade = 'D+' THEN 1.5
                   WHEN Enrollments.Grade = 'D'  THEN 1.0
                   WHEN Enrollments.Grade = 'F'  THEN 0.0
                   ELSE NULL
               END
           ) AS Lowest_Grade_Value
    FROM Enrollments
    JOIN Students ON Enrollments.Person_ID = Students.Person_ID
    JOIN Persons ON Students.Person_ID = Persons.Person_ID
    JOIN Course_Offerings ON Enrollments.Course_Offering_ID = Course_Offerings.Course_Offering_ID
    GROUP BY Students.Student_ID, Persons.Person_First_Name,
             Persons.Person_Last_Name,Course_Offerings.Term_ID
),
Ranked_GPA AS (
    SELECT GPA_Per_Student.Student_ID, GPA_Per_Student.Person_First_Name,
           GPA_Per_Student.Person_Last_Name, GPA_Per_Student.Term_ID,
           GPA_Per_Student.GPA,
           ROW_NUMBER() OVER (
               PARTITION BY GPA_Per_Student.Term_ID
               ORDER BY GPA_Per_Student.GPA DESC, GPA_Per_Student.Lowest_Grade_Value DESC
           ) AS Rank_Order
    FROM GPA_Per_Student
)
SELECT Ranked_GPA.Student_ID, Ranked_GPA.Person_First_Name,
       Ranked_GPA.Person_Last_Name, Ranked_GPA.Term_ID,
       Ranked_GPA.GPA
FROM Ranked_GPA
WHERE Ranked_GPA.Rank_Order = 1;
GO 

-- END Query 14


/* - - - - - - - - - - - - - - - - BUFFER COMMENT - - - - - - - - - - - - - - - - */


-- Start Query 15

CREATE VIEW [v14_Advisor_Load_By_Semester] AS
SELECT Persons.Person_ID AS Advisor_ID, Persons.Person_First_Name,
       Persons.Person_Last_Name,
       COUNT(DISTINCT Advising_Appointments.Student_ID) AS Num_Students_Advised,
       COUNT(Advising_Appointments.Appointment_ID) AS Num_Sessions
FROM Advising_Appointments
JOIN Students
  ON Advising_Appointments.Student_ID = Students.Student_ID
JOIN Persons
  ON Advising_Appointments.Advisor_ID = Persons.Person_ID
JOIN Major_Student_Bridge
  ON Students.Student_ID = Major_Student_Bridge.Student_ID
JOIN Majors
  ON Major_Student_Bridge.Major_ID = Majors.Major_ID
JOIN Departments
  ON Majors.Department_ID = Departments.Department_ID
WHERE Departments.Department_ID = 7
  AND Advising_Appointments.Advisor_ID IN (612, 563, 344, 169, 118, 93)
  AND Advising_Appointments.Appointment_Date_Time >= '2024-01-01'
  AND Advising_Appointments.Appointment_Date_Time <= '2024-05-31'
GROUP BY Persons.Person_ID, Persons.Person_First_Name, Persons.Person_Last_Name;
GO

-- END Query 15

------------------------------ Views ---------------------------------

/* - - - - - - View 1 - - - - - - */

-- Use this to grab the transcript of any person enrolled in a course (Person_ID 616 - 675).
SELECT *
FROM [v1_Transcript]
WHERE [Person_ID] = 670 -- Set to someone with a Person_ID of 670
ORDER BY [Term_Name], [Course_Number];


/* - - - - - - View 2 - - - - - - */

-- Use this to report the number of students in a specific major.
SELECT *
FROM [v2_Completion_Report]
WHERE Major_ID IN (9,21); -- Use either 9 for CSCI or 21 for ISAT or this default for both.

/* - - - - - - View 3 - - - - - - */

-- Use this to find the number of students who passed their courses 
-- during a specific semester.
SELECT *
FROM [v3_Student_Progress_Report]
WHERE Term_ID IN (103, 104, 105) -- Demo set to Spring 2024
ORDER BY Total_Student_Credits DESC, Term_Name,
         Major_Name, Classification, Person_Last_Name,
         Person_First_Name;


/* - - - - - - View 4 - - - - - - */

-- Use this to report all classes offered by the Department of Computer Science and Mathematics. 
SELECT *
FROM [v4_Course_Report];

/* - - - - - - View 5 - - - - - - */

-- Use this to find how many students are within a certain 
-- GPA range at a given semester.
SELECT GPA_Range, Student_Count
FROM [v5_Student_GPA_Report]
WHERE Major_ID = 9 -- Set to CSCI students
  AND Term_ID = 107;


/* - - - - - - View 6 - - - - - - */

-- Use this to track the amount of students on GPA probation.
-- Note: it is set to Fall 2023 and Spring 2024 full term.

SELECT *
FROM [v5_Student_Academic_Probation];

/* - - - - - - View 7 - - - - - - */

-- This query is set to track students who exited probation from Fall 2023 Full Term
-- to Spring 2024 Full Term. However if you were to want to track students who had 
-- half term classes you would need to add multiple Term_ID's. 
-- An example of this is adding all Term_ID's relating to Fall of 2024 to Spring of 2025. 

SELECT *
FROM [v6_Student_Academic_Improvement]
WHERE Major_ID = 9
  AND Term_ID = 103;

/* - - - - - - View 8 - - - - - - */

-- Use this to find the number of students in a given semester via Term_ID's
-- And  to track how many people are enrolled at a given time. In addition if they are
-- Are on academic probation, about to graduate, and their overall GPA.
SELECT * 
FROM [v7_Program_Dashboard]
WHERE Term_ID IN (103, 104, 105);-- Change Terms for semester here, set to Spring 2024.

/* - - - - - - View 9 - - - - - - */

-- Use this to find in a given semester how many people enrolled in a course are
-- Repeating said course and what their grades were before and after re-taking said course.
-- (If grade after exists yet)
SELECT *
FROM [v8_Student_Repeating_Courses_Report];

/* - - - - - - View 10 - - - - - - */

-- Use this to find top 5 Computer Science/Math courses by GPA
SELECT TOP 5 Course_ID, Course_Title_Short, Avg_GPA
FROM [v9_Top_Bottom_Courses_GPA]
ORDER BY Avg_GPA DESC;

-- Use this to find bottom 5 Computer Science/Math courses by GPA.
SELECT TOP 5 Course_ID, Course_Title_Short, Avg_GPA
FROM [v9_Top_Bottom_Courses_GPA]
ORDER BY Avg_GPA ASC;

/* - - - - - - View 11 - - - - - - */

-- Use this to find the rooms most used or sent to ASC for least used if you wish.
SELECT *
FROM [v10_Classroom_Usage_Report]
ORDER BY Num_Classes DESC;

/* - - - - - - View 12 - - - - - - */

-- Use this to find instructors with the highest teaching load, set to ASC for
-- instructors with lowest teaching load IF you wish.
SELECT *
FROM [v11_Instructor_Load_By_Semester]
ORDER BY Num_Courses DESC, Num_Students DESC;

/* - - - - - - View 13 - - - - - - */

-- Use this to find the students whos GPA dropped from Fall 2024 to Spring 2025
SELECT *
FROM [v12_Student_GPA_Drop]
ORDER BY GPA_Drop DESC;

/* - - - - - - View 14 - - - - - - */

-- Use this to find which student in a given semester has the highest GPA
-- and to find out what that students GPA is. 
SELECT *
FROM v13_Student_Top_GPA_Report
WHERE Term_ID IN (103, 104, 105); -- Change Terms for semester here, set to Spring 2024.

/* - - - - - - View 15 - - - - - - */


-- Use this to find which advisor has the highest advising work load during a given semester,
-- as of now this query is set to the semester of Spring 2024.
SELECT *
FROM [v14_Advisor_Load_By_Semester];