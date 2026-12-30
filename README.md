
# Gym Management System

A relational database management system developed using MySQL to streamline gym operations, including membership management, subscriptions, fitness classes, bookings, trainers, and payments.

## Project Objectives

- Design a structured and normalized relational database.
- Maintain data integrity through constraints and triggers.
- Manage gym memberships and subscriptions.
- Organize fitness classes and member bookings.
- Track payments and generate analytical reports.

## Technologies Used

- MySQL 8.0
- MySQL Workbench
- SQL
- Entity-Relationship Modeling
- Relational Database Design

## Database Overview

| Component | Count |
|---|---:|
| Tables | 8 |
| Attributes | 52 |
| Sample Records | 151 |
| SQL Tasks | 12 |
| Triggers | 11 |

## Database Entities

- Members
- MemberProfiles
- MembershipPlans
- Subscriptions
- Trainers
- FitnessClasses
- ClassBookings
- Payments

## Key Features

- Membership and subscription management
- Fitness class scheduling and booking
- Trainer schedule conflict detection
- Class capacity validation
- Payment tracking and validation
- Referential integrity enforcement
- Third Normal Form (3NF)
- SQL reporting and analytical queries

## Database Design

The database implements one-to-one, one-to-many, and many-to-many relationships, including mandatory and optional participation.

### Entity-Relationship Diagram

![Gym Management System ERD](Gym_Management_ERD.png)

## Getting Started

1. Install MySQL Server and MySQL Workbench.
2. Run `01_Create_Database.sql`.
3. Run `01b_Business_Rules.sql`.
4. Run `02_Insert_Data.sql`.
5. Execute the tasks in `03_SQL_Queries.sql`.
6. Run the integrity tests individually in `04_Integrity_Tests.sql`, following the transaction instructions.

Alternatively, import the provided database backup into a fresh, isolated MySQL environment.

## Testing

The project includes integrity tests, MySQL Workbench execution evidence, and independently calculated query results.

All sample database records are synthetic.

## Author

**Dana Taha**

Computer Engineering Student  
Arab American University

## Academic Project

Introduction to Database Systems & Database Lab  
Academic Year 2026–2027
