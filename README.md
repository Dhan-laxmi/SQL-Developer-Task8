# 📘 Library Management System – Task 8

## 📌 Objective

To learn and implement *Stored Procedures* and *User-Defined Functions (UDFs)* in MySQL, using parameters, conditional logic, and validations to handle real-time library operations.

---

## 🛠 Tools & Technologies

* *MySQL 8.x*
* *MySQL Workbench*
* SQL (DDL, DML, Stored Procedures, Functions)

---

## 📂 Deliverables

### ✅ Stored Procedure – sp_issue_book

* Issues a book to a member after validating:

  * Whether the *Member exists*.
  * Whether the *Book exists*.
  * Whether the book is *already issued and not returned*.
  * Whether the *Issue Date is valid (not in the future)*.
* If all checks pass → inserts a new row into issued_books.

---

### ✅ Function – fn_calc_fine

* Calculates fine for a given issued book (IssuedID).
* Logic:

  * 14 days allowed without fine.
  * If overdue → calculate (days_overdue × rate_per_day) (default ₹5 per day).
  * Uses CURDATE() if the book is not yet returned.

---

### ✅ Stored Procedure with OUT Parameter – sp_author_book_count

* Takes AuthorID as input.
* Returns total number of books written by that author into an *OUT parameter*.

---

## 🎯 Learning Outcomes

* Understood how to *create and use Stored Procedures* with IN and OUT parameters.
* Learned to build *Functions* with business logic (fine calculation).
* Practiced *conditional checks* (IF, EXISTS, NOT EXISTS) and error handling (SIGNAL).
* Gained experience in writing *reusable SQL logic* for real-world use cases.

---
