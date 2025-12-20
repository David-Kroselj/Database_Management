# Database_Management
# University Academic Records Database System

A comprehensive relational database system managing 25,000+ academic records across 13 normalized tables, designed to handle complex enrollment scenarios, GPA tracking, and academic advising workflows.

## Overview

This project implements a Third Normal Form (3NF) normalized database in Microsoft Azure SQL Database, modeling real-world university operations. The system addresses non-trivial data modeling challenges including non-student course enrollment, team-taught classes, dual major tracking, and cross-departmental academic advising.

## Key Features

**Complex Business Logic:**
- Non-student course enrollments (community members, continuing education)
- Multiple instructors per course (team teaching scenarios)
- Dual major tracking with many-to-many relationships
- Weighted GPA calculation across multiple terms
- Academic advising appointment scheduling system
- Multiple course offerings per semester with section management

**Data Engineering:**
- Integration of 25,000+ records from two separate data sources (23K and 2K row datasets)
- FERPA-compliant synthetic student data mapped to real course catalog
- Data cleaning and normalization from Excel to relational model
- Performance-optimized schema design for large-scale queries

**Advanced SQL Implementation:**
- 15 complex analytical views utilizing multi-table JOINs
- Aggregate functions for enrollment analysis and GPA calculations
- Subqueries and window functions for advanced reporting
- Referential integrity constraints across all relationships

## Technical Stack

- **Database Platform:** Microsoft Azure SQL Database
- **Development Tools:** SQL Server Management Studio (SSMS)
- **Query Language:** T-SQL
- **Data Sources:** Excel (integrated 25,000+ records)
- **Version Control:** Git/GitHub

## Database Architecture

**Schema Design:** 13 interconnected tables in Third Normal Form (3NF)

### Core Tables

**Students**
- `Student_ID` (INT, PK)
- `Person_ID` (INT, FK → Persons)

**Persons**
- `Person_ID` (INT, PK)
- `Person_First_Name`, `Middle_Initial`, `Person_Last_Name`
- `Person_Email` (VarChar(254))
- *Shared entity for students, instructors, and advisors*

**Courses**
- `Course_ID` (INT, PK)
- `Subject_ID` (FK → Subjects)
- `Course_Number`, `Course_Title_Short`, `Course_Title_Long`
- `Min_Credits`, `Max_Credits`
- `Course_Status_Code`, `Schedule_Type`, `Course_Status_Description`

**Course_Offerings**
- `Course_Offering_ID` (INT, PK)
- `Course_ID` (FK → Courses), `Location_ID` (FK → Locations), `Term_ID` (FK → Terms)
- `CRN`, `Days`, `Meeting_Type`, `Start_Time`, `End_Time`
- `Max_Enrollment`, `Actual_Enrollment`, `Section`, `Title`
- *Specific course sections by term and location*

**Enrollments**
- `Enrollment_ID` (INT, PK)
- `Course_Offering_ID` (FK → Course_Offerings)
- `Person_ID` (FK → Persons)
- `Student_Credits`, `Grade`
- *Student course registrations with grades*

**Majors**
- `Major_ID` (INT, PK)
- `Major_Name` (VarChar(50))
- `Department_ID` (FK → Departments)

**Major_Student_Bridge**
- `Major_Student_ID` (PK)
- `Major_ID` (FK → Majors)
- `Student_ID` (FK → Students)
- *Junction table enabling dual major support*

**Departments**
- `Department_ID` (INT, PK)
- `Department_Name`, `Department_Code`

**Subjects**
- `Subject_ID` (INT, PK)
- `Subject_Code`, `Subject_Name`
- `Department_ID` (FK → Departments)

**Terms**
- `Term_ID` (INT, PK)
- `Term_Name`, `Start_Date`, `End_Date`
- `Academic_Term_Type`

**Locations**
- `Location_ID` (INT, PK)
- `Building_Name`, `Room_Number`

**Course_Instructors**
- `Course_Instructor_ID` (INT, PK)
- `Course_Offering_ID` (FK → Course_Offerings)
- `Person_ID` (FK → Persons)
- *Junction table for team teaching support*

**Advising_Appointments**
- `Appointment_ID` (INT, PK)
- `Student_ID` (FK → Students)
- `Advisor_ID` (FK → Persons)
- `Appointment_Date_Time`, `Advising_Desc`

## Setup Instructions

### Prerequisites
- SQL Server Management Studio (SSMS)
- Access to Microsoft Azure SQL Database
- Basic understanding of T-SQL

### Installation Steps

1. **Clone the repository**
```bash
   git clone https://github.com/David-Kroselj/Database_Management.git
```

2. **Connect to Azure SQL Database**
   - Open SQL Server Management Studio
   - Connect to your Azure SQL Database instance

3. **Execute Schema Creation Script**
   - Open `B320_Team_05_CreatePopulate.sql` in SSMS
   - Execute the entire script (F5)
   - This will create all 13 tables and insert 25,000+ records

4. **Create Analytical Views**
   - Open `B320_Team_05_Views.sql` in SSMS
   - Execute the entire script (F5)
   - This creates 15 complex views for data analysis

5. **Test the Views**
   - Navigate to the bottom of `B320_Team_05_Views.sql`
   - Highlight any view query
   - Execute to see results

## Analytical Views

The project includes 15 sophisticated SQL views demonstrating:

- **Multi-Table Joins:** Queries spanning 4+ tables with complex relationships
- **Aggregate Functions:** SUM, AVG, COUNT for enrollment metrics and GPA calculations
- **Subqueries:** Nested queries for filtered datasets and comparative analysis
- **Group By Operations:** Enrollment summaries by department, term, and major
- **Calculated Fields:** Weighted GPA, enrollment percentages, capacity analysis

**Sample Use Cases:**
- Student GPA reports with dual major tracking
- Course enrollment summaries by department and term
- Instructor teaching load analysis
- Advising appointment tracking and completion rates
- Non-traditional student enrollment patterns (via Person_ID in Enrollments)

## Project Highlights

**Scale & Performance:**
- Manages 25,000+ records with optimized query response times
- Efficient schema design supporting complex joins across 13 tables
- Strategic indexing on primary and foreign keys

**Data Quality & Compliance:**
- FERPA-compliant approach using synthetic student data
- Realistic data modeling matching actual university operations
- Comprehensive referential integrity with foreign key constraints

**Problem-Solving:**
- Handled edge cases: non-students taking courses (Person_ID in Enrollments without Student_ID)
- Team teaching support via Course_Instructors junction table
- Dual major tracking via Major_Student_Bridge
- Flexible schema accommodating multiple terms and course sections

## Development Metrics

- **Team Size:** 2 developers
- **Lines of SQL:** 2,000+ (schema, inserts, views)
- **Data Records:** 25,000+ across 13 tables
- **Normalization:** Third Normal Form (3NF)
- **Views Created:** 15 complex analytical queries

## Technical Skills Demonstrated

`Database Design` `Data Modeling` `SQL` `T-SQL` `Azure SQL Database` `Data Normalization` `ETL` `Query Optimization` `Relational Databases` `Data Integration` `SSMS` `Git` `Version Control` `FERPA Compliance` `Synthetic Data Generation` `Foreign Key Constraints` `Junction Tables`

## Future Enhancements

Potential expansions for production deployment:
- Stored procedures for common CRUD operations
- Triggers for audit logging and data validation
- Role-based access control (RBAC) implementation
- Backup and disaster recovery procedures
- Performance monitoring and index optimization
- RESTful API layer for application integration

## License

This project was developed as part of academic coursework at the University of South Carolina Beaufort.

## Contact

**David Kroselj**  
[GitHub](https://github.com/David-Kroselj) 

---

*Built with attention to real-world database design principles, this project demonstrates comprehensive understanding of relational database architecture, SQL query optimization, and complex business logic implementation.*
