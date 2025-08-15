# SQL Internship Task 8: Stored Procedures and Functions

## Overview
This repository demonstrates advanced usage of stored procedures and functions in MySQL, going beyond the basic requirements by:

- Creating a sample database with tables (Employees and Departments).
  
- Implementing multiple stored procedures with parameters, conditional logic, validation, loops, and procedure chaining.
  
- Creating both scalar and table-valued functions, including one that calls another.
  
- Adding a trigger for automatic data handling.
  
- Including demonstration queries to call and test the routines.

## Key Concepts Covered
- Procedures vs. Functions (Procedures for actions, Functions for returning values).
  
- IN/OUT parameters (Used IN parameters here; OUT can be added for more complex returns).
  
- Functions returning tables (Table-valued function example).
  
- Loops in procedures (Cursor-based loop in BatchSalaryRaise).
  
- Triggers (Before insert trigger).
  
- Benefits: Reusability, modularity, performance, security.

## How to Run
1. Open MySQL Workbench.
   
2. Connect to your MySQL server.
   
3. Run the 'task8.sql' script.
 
4. Test the calls at the end of the script.
   

## Interview Questions Insights

- Difference: Procedures don't return values directly; functions do.
  
- IN/OUT: IN for input, OUT for output.
  
- Functions can return tables in MySQL via table-valued functions.
  
- RETURN in functions to send back the result.
  
- Call procedures with CALL statement.
  
- Benefits: Code reuse, reduced network traffic.
  
- Procedures can have loops (e.g., WHILE, LOOP).
  
- Scalar returns single value; table-valued returns dataset.
  
- Trigger: Event-driven code (e.g., before insert).
  
- Debug: Use Workbench debugger or add SELECT statements for logging.
