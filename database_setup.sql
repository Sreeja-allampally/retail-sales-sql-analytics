/*
Project: Retail Sales Database Design & SQL Analytics
Author: NagaSreeja Allampally
Database: SQLite
Purpose: Create and populate a normalized retail sales
         database for business analysis.
*/

PRAGMA foreign_keys = ON;

-- 1. Database schema
CREATE TABLE DEPARTMENT (
    DeptID INTEGER PRIMARY KEY,
    DeptName TEXT NOT NULL
);

CREATE TABLE PRODCAT (
    ProdCatID TEXT NOT NULL PRIMARY KEY,
    ProdCatName TEXT NOT NULL
);

CREATE TABLE COMMISSION (
    CommClass TEXT NOT NULL PRIMARY KEY,
    CommRate NUMERIC NOT NULL CHECK (CommRate BETWEEN 0 AND 1)
);

CREATE TABLE SALESREP (
    SalesRepID TEXT NOT NULL PRIMARY KEY,
    SalesRepFName TEXT NOT NULL,
    SalesRepLName TEXT NOT NULL,
    CommClass TEXT NOT NULL,
    DeptID INTEGER NOT NULL,
    FOREIGN KEY (CommClass) REFERENCES COMMISSION(CommClass),
    FOREIGN KEY (DeptID) REFERENCES DEPARTMENT(DeptID)
);

CREATE TABLE CUSTOMER (
    CustID TEXT NOT NULL PRIMARY KEY,
    CustFName TEXT NOT NULL,
    CustLName TEXT NOT NULL,
    CustPhone TEXT,
    SalesRepID TEXT NOT NULL,
    FOREIGN KEY (SalesRepID) REFERENCES SALESREP(SalesRepID)
);

CREATE TABLE PRODUCT (
    ProdID INTEGER PRIMARY KEY,
    ProdName TEXT NOT NULL,
    ProdCatID TEXT NOT NULL,
    ProdPrice NUMERIC NOT NULL CHECK (ProdPrice >= 0),
    FOREIGN KEY (ProdCatID) REFERENCES PRODCAT(ProdCatID)
);

CREATE TABLE ORDERS (
    OrderID INTEGER PRIMARY KEY,
    OrderDate TEXT NOT NULL,
    CustID TEXT NOT NULL,
    FOREIGN KEY (CustID) REFERENCES CUSTOMER(CustID)
);

CREATE TABLE ORDERDETAIL (
    OrderID INTEGER NOT NULL,
    ProdID INTEGER NOT NULL,
    ProdQty INTEGER NOT NULL CHECK (ProdQty > 0),
    ProdPrice NUMERIC NOT NULL CHECK (ProdPrice >= 0),
    PRIMARY KEY (OrderID, ProdID),
    FOREIGN KEY (OrderID) REFERENCES ORDERS(OrderID),
    FOREIGN KEY (ProdID) REFERENCES PRODUCT(ProdID)
);

-- 2. Populate reference and transaction tables
INSERT INTO DEPARTMENT VALUES
    (10, 'Store Sales'),
    (14, 'Corp Sales'),
    (16, 'Web Sales');

INSERT INTO PRODCAT VALUES
    ('1', 'Hand Tools'),
    ('2', 'Power Tools'),
    ('3', 'Measuring Tools'),
    ('4', 'Fasteners'),
    ('5', 'Hardware'),
    ('6', 'Misc');

INSERT INTO COMMISSION VALUES
    ('A', 0.10),
    ('B', 0.08),
    ('C', 0.05),
    ('Z', 0.00);

INSERT INTO SALESREP VALUES
    ('08', 'Kay', 'Price', 'C', 14),
    ('10', 'Alice', 'Jones', 'A', 10),
    ('12', 'Greg', 'Taylor', 'B', 14),
    ('14', 'Sara', 'Day', 'Z', 10),
    ('20', 'Bob', 'Jackson', 'B', 10),
    ('22', 'Micah', 'Moore', 'Z', 16);

INSERT INTO CUSTOMER VALUES
    ('S100', 'John', 'Smith', '2145551212', '10'),
    ('A120', 'Jane', 'Adams', '8175553434', '12'),
    ('J090', 'Tim', 'Jones', NULL, '14'),
    ('B200', 'Ann', 'Brown', '9725557979', '08'),
    ('G070', 'Kate', 'Green', '8175551034', '20'),
    ('S120', 'Nicole', 'Sims', NULL, '22');

INSERT INTO PRODUCT VALUES
    (121, 'BD Hammer', '1', 8.00),
    (228, 'Makita Power Drill', '2', 65.00),
    (480, '1#BDNails', '4', 3.00),
    (407, '1#BDScrews', '4', 4.25),
    (610, '3M Duct Tape', '6', 1.75),
    (618, '3M Masking Tape', '6', 1.25),
    (380, 'Acme Yard Stick', '3', 1.25),
    (535, 'Schlage Door Knob', '5', 7.50),
    (123, 'Acme Pry Bar', '1', 6.25),
    (229, 'BD Power Drill', '2', 59.00),
    (124, 'Acme Hammer', '1', 6.50),
    (235, 'Makita Power drill', '2', 65.00);

INSERT INTO ORDERS VALUES
    (100, '2022-01-24', 'S100'),
    (101, '2022-01-25', 'A120'),
    (102, '2022-01-25', 'J090'),
    (103, '2022-01-26', 'B200'),
    (104, '2022-01-26', 'S100'),
    (105, '2022-01-26', 'B200'),
    (106, '2022-01-27', 'G070'),
    (107, '2022-01-27', 'J090'),
    (108, '2022-01-27', 'S120');

-- Store historical transaction prices separately from current catalog prices.
INSERT INTO ORDERDETAIL VALUES
    (100, 121, 2, 8.00),
    (100, 228, 1, 65.00),
    (100, 480, 4, 3.00),
    (100, 407, 4, 4.25),
    (101, 610, 200, 1.75),
    (101, 618, 100, 1.25),
    (102, 380, 2, 1.25),
    (102, 121, 1, 7.00),
    (102, 535, 4, 7.50),
    (103, 121, 50, 7.00),
    (103, 123, 20, 6.25),
    (104, 229, 1, 50.00),
    (104, 610, 200, 1.75),
    (104, 380, 2, 1.25),
    (104, 535, 4, 7.50),
    (105, 610, 200, 1.75),
    (105, 123, 40, 5.00),
    (106, 124, 1, 6.50),
    (107, 229, 1, 59.00),
    (108, 235, 1, 65.00);

-- 3. Update customer and order records
UPDATE CUSTOMER
SET CustPhone = '2145551234'
WHERE CustID = 'B200';

INSERT INTO CUSTOMER VALUES
    ('G119', 'Amanda', 'Green', NULL, '14');

UPDATE ORDERS
SET OrderDate = '2022-01-28'
WHERE OrderID = 108;

INSERT INTO ORDERS VALUES
    (109, '2022-01-28', 'G119');

UPDATE ORDERDETAIL
SET ProdPrice = 62.00
WHERE OrderID = 108 AND ProdID = 235;

INSERT INTO ORDERDETAIL VALUES
    (108, 407, 1, 5.25),
    (108, 618, 2, 2.15),
    (109, 121, 1, 8.25),
    (109, 480, 1, 3.75);

-- 4. Validate database contents
SELECT * FROM DEPARTMENT ORDER BY DeptID;
SELECT * FROM PRODCAT ORDER BY ProdCatID;
SELECT * FROM COMMISSION ORDER BY CommClass;
SELECT * FROM SALESREP ORDER BY SalesRepID;
SELECT * FROM CUSTOMER ORDER BY CustID;
SELECT * FROM PRODUCT ORDER BY ProdID;
SELECT * FROM ORDERS ORDER BY OrderID;
SELECT * FROM ORDERDETAIL ORDER BY OrderID, ProdID;

-- No rows returned indicates no foreign key violations.
PRAGMA foreign_key_check;
