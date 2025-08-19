DELIMITER $$

CREATE PROCEDURE sp_issue_book (
  IN p_MemberID INT,
  IN p_BookID   INT,
  IN p_IssueDate DATE
)
BEGIN
  -- validate member
  IF NOT EXISTS (SELECT 1 FROM members WHERE MemberID = p_MemberID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Member does not exist';
  END IF;

  -- validate book
  IF NOT EXISTS (SELECT 1 FROM books WHERE BookID = p_BookID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Book does not exist';
  END IF;

  -- check availability: already issued and not returned?
  IF EXISTS (SELECT 1 FROM issued_books 
             WHERE BookID = p_BookID AND Returndate IS NULL) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Book is already issued';
  END IF;

  -- optional: disallow future issue dates
  IF p_IssueDate IS NOT NULL AND p_IssueDate > CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Issue date cannot be in the future';
  END IF;

  -- do the insert
  INSERT INTO issued_books (BookID, MemberID, Issuedate, Returndate)
  VALUES (p_BookID, p_MemberID, COALESCE(p_IssueDate, CURDATE()), NULL);
END $$

DELIMITER ;


CALL sp_issue_book(2, 3, '2025-08-15');  -- (MemberID, BookID, IssueDate)
SELECT LAST_INSERT_ID() AS NewIssuedID;   -- get the new IssuedID if it’s AUTO_INCREMENT

SHOW CREATE PROCEDURE sp_issue_book\G



DELIMITER $$

CREATE FUNCTION fn_calc_fine(p_IssuedID INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
  DECLARE v_issue DATE;
  DECLARE v_return DATE;
  DECLARE v_days_over INT DEFAULT 0;
  DECLARE v_rate DECIMAL(10,2) DEFAULT 5.00;
  DECLARE v_fine DECIMAL(10,2);

  -- fetch dates for this issue
  SELECT Issuedate, Returndate
  INTO v_issue, v_return
  FROM issued_books
  WHERE IssuedID = p_IssuedID;

  -- safety: if no such issue, return 0
  IF v_issue IS NULL THEN
    RETURN 0.00;
  END IF;

  -- if not returned yet, use today's date
  IF v_return IS NULL THEN
    SET v_return = CURDATE();
  END IF;

  -- days overdue beyond 14
  SET v_days_over = GREATEST(DATEDIFF(v_return, v_issue) - 14, 0);
  SET v_fine = v_days_over * v_rate;

  RETURN v_fine;
END $$

DELIMITER ;


-- If you just issued a book, capture the id:
SET @id := LAST_INSERT_ID();
SELECT fn_calc_fine(@id) AS FineToday;

-- Or for any known IssuedID:
SELECT fn_calc_fine(5) AS FineForIssue1;

DELIMITER $$

SHOW CREATE FUNCTION fn_calc_fine;
 

CREATE PROCEDURE sp_author_book_count(
  IN  p_AuthorID INT,
  OUT p_Total INT
)
BEGIN
  SELECT COUNT(*) INTO p_Total
  FROM books
  WHERE AuthorID = p_AuthorID;
END $$

DELIMITER ;

CALL sp_author_book_count(1, @total);
SELECT @total AS TotalBooksByAuthor3;

DROP PROCEDURE IF EXISTS sp_issue_book;
DROP FUNCTION  IF EXISTS fn_calc_fine;




