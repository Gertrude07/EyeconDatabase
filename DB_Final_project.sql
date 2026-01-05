-
-- EyeCon Inventory Management System
-- Complete SQL File with Database Schema, 
-- Test Data, and Functional Queries
--

-- SECTION 1: DATABASE CREATION
DROP DATABASE IF EXISTS eyecon_smart_inventory;
CREATE DATABASE eyecon_smart_inventory;
USE eyecon_smart_inventory;

-- SECTION 2: TABLE CREATION
-- Lookup Tables (Reference Data)
CREATE TABLE TransactionTypes (
    TransactionTypeID INT AUTO_INCREMENT PRIMARY KEY,
    TypeName VARCHAR(20) NOT NULL UNIQUE,
    Description VARCHAR(100)
);

CREATE TABLE PaymentStatuses (
    PaymentStatusID INT AUTO_INCREMENT PRIMARY KEY,
    StatusName VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE PaymentMethodTypes (
    MethodTypeID INT AUTO_INCREMENT PRIMARY KEY,
    MethodName VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE ProductCategories (
    CategoryID INT AUTO_INCREMENT PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL UNIQUE,
    ProductType VARCHAR(50) NOT NULL,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Core Entities
CREATE TABLE Customers (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50),
    PhoneNumber VARCHAR(20),
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE Suppliers (
    SupplierID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50),
    PhoneNumber VARCHAR(20),
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE Products (
    ProductID INT AUTO_INCREMENT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    CategoryID INT NOT NULL,
    SellingPrice DECIMAL(10,2) NOT NULL,
    CostPrice DECIMAL(10,2) NOT NULL,
    CurrentStock INT NOT NULL DEFAULT 0,
    ReorderLevel INT NOT NULL DEFAULT 10,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (CategoryID) REFERENCES ProductCategories(CategoryID)
);

-- Transaction System
CREATE TABLE Transactions (
    TransactionID INT AUTO_INCREMENT PRIMARY KEY,
    TransactionTypeID INT NOT NULL,
    TotalAmount DECIMAL(10,2) NOT NULL,
    TransactionDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (TransactionTypeID) REFERENCES TransactionTypes(TransactionTypeID)
);

CREATE TABLE Sales (
    SaleID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT,
    TransactionID INT NOT NULL,
    Subtotal DECIMAL(10,2) NOT NULL,
    TotalAmount DECIMAL(10,2) NOT NULL,
    PaymentStatusID INT NOT NULL,
    SaleDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Notes TEXT,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (TransactionID) REFERENCES Transactions(TransactionID),
    FOREIGN KEY (PaymentStatusID) REFERENCES PaymentStatuses(PaymentStatusID),
    UNIQUE (TransactionID)
);

CREATE TABLE Restocks (
    RestockID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierID INT NOT NULL,
    TransactionID INT NOT NULL,
    Subtotal DECIMAL(10,2) NOT NULL,
    TotalAmount DECIMAL(10,2) NOT NULL,
    PaymentStatusID INT NOT NULL,
    RestockDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Notes TEXT,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),
    FOREIGN KEY (TransactionID) REFERENCES Transactions(TransactionID),
    FOREIGN KEY (PaymentStatusID) REFERENCES PaymentStatuses(PaymentStatusID),
    UNIQUE (TransactionID)
);

-- Payment System
CREATE TABLE Payments (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    TransactionID INT NOT NULL,
    TotalAmount DECIMAL(10,2) NOT NULL,
    AmountPaid DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    Balance DECIMAL(10,2) GENERATED ALWAYS AS (TotalAmount - AmountPaid) VIRTUAL,
    PaymentDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PaymentStatusID INT NOT NULL,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (TransactionID) REFERENCES Transactions(TransactionID),
    FOREIGN KEY (PaymentStatusID) REFERENCES PaymentStatuses(PaymentStatusID)
);

CREATE TABLE PaymentMethods (
    PaymentMethodID INT AUTO_INCREMENT PRIMARY KEY,
    PaymentID INT NOT NULL,
    MethodTypeID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    Reference VARCHAR(100),
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (PaymentID) REFERENCES Payments(PaymentID),
    FOREIGN KEY (MethodTypeID) REFERENCES PaymentMethodTypes(MethodTypeID)
);

-- Transaction Details
CREATE TABLE SalesDetails (
    SaleDetailID INT AUTO_INCREMENT PRIMARY KEY,
    SaleID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    SellingPrice DECIMAL(10,2) NOT NULL,
    Subtotal DECIMAL(10,2) GENERATED ALWAYS AS (Quantity * SellingPrice) VIRTUAL,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (SaleID) REFERENCES Sales(SaleID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

CREATE TABLE RestockDetails (
    RestockDetailID INT AUTO_INCREMENT PRIMARY KEY,
    RestockID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    CostPrice DECIMAL(10,2) NOT NULL,
    Subtotal DECIMAL(10,2) GENERATED ALWAYS AS (Quantity * CostPrice) VIRTUAL,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (RestockID) REFERENCES Restocks(RestockID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- SECTION 3: TEST DATA POPULATION
-- Insert reference data
INSERT IGNORE INTO TransactionTypes (TransactionTypeID, TypeName, Description) VALUES 
(1, 'Sale', 'Customer sales transaction'),
(2, 'Restock', 'Inventory restocking transaction');

INSERT IGNORE INTO PaymentStatuses (PaymentStatusID, StatusName) VALUES 
(1, 'Paid'), (2, 'Unpaid'), (3, 'Partial'), (4, 'Failed'), (5, 'Pending');

INSERT IGNORE INTO PaymentMethodTypes (MethodTypeID, MethodName) VALUES 
(1, 'Cash'), (2, 'Credit Card'), (3, 'Debit Card'), 
(4, 'Bank Transfer'), (5, 'Mobile Money'), (6, 'Other');

-- Insert Product Categories (Strong Entity - 5 records)
INSERT IGNORE INTO ProductCategories (CategoryID, CategoryName, ProductType) VALUES 
(1, 'Frames', 'Eyeglass Frames'),
(2, 'Lenses', 'Prescription Lenses'),
(3, 'Sunglasses', 'Premium Sunglasses'),
(4, 'Contact Lenses', 'Daily Disposable'),
(5, 'Cleaning', 'Maintenance Products');

-- Insert Customers (Strong Entity - 5 records)
INSERT IGNORE INTO Customers (CustomerID, FirstName, LastName, PhoneNumber) VALUES 
(1, 'John', 'Smith', '555-0101'),
(2, 'Emily', 'Johnson', '555-0102'),
(3, 'Michael', 'Williams', '555-0103'),
(4, 'Sarah', 'Brown', '555-0104'),
(5, 'David', 'Jones', '555-0105');

-- Insert Suppliers (Strong Entity - 5 records)
INSERT IGNORE INTO Suppliers (SupplierID, FirstName, LastName, PhoneNumber) VALUES 
(1, 'Optical', 'Supplies Inc', '555-0201'),
(2, 'Vision', 'Technologies Ltd', '555-0202'),
(3, 'Lens', 'Masters Co', '555-0203'),
(4, 'Frame', 'Creators LLC', '555-0204'),
(5, 'EyeCare', 'Products Intl', '555-0205');

-- Insert Products (Strong Entity - 5 records)
INSERT IGNORE INTO Products (ProductID, ProductName, CategoryID, SellingPrice, CostPrice, CurrentStock, ReorderLevel) VALUES 
(1, 'Classic Black Frames', 1, 89.99, 45.00, 25, 5),
(2, 'Progressive Lenses', 2, 129.99, 65.00, 40, 10),
(3, 'Aviator Sunglasses', 3, 149.99, 75.00, 15, 5),
(4, 'Daily Contacts 30pk', 4, 39.99, 20.00, 50, 20),
(5, 'Lens Cleaning Kit', 5, 14.99, 7.50, 30, 10);

-- Insert Transactions (10 records - mixed sales and restocks)
INSERT IGNORE INTO Transactions (TransactionID, TransactionTypeID, TotalAmount, TransactionDate) VALUES 
-- Sales
(1, 1, 249.98, '2023-01-15 10:30:00'),
(2, 1, 89.99, '2023-01-16 14:15:00'),
(3, 1, 164.98, '2023-01-17 11:45:00'),
(4, 1, 299.97, '2023-01-18 16:20:00'),
(5, 1, 54.97, '2023-01-19 09:10:00'),
-- Restocks
(6, 2, 450.00, '2023-01-10 08:00:00'),
(7, 2, 260.00, '2023-01-11 09:30:00'),
(8, 2, 300.00, '2023-01-12 10:45:00'),
(9, 2, 80.00, '2023-01-13 14:00:00'),
(10, 2, 225.00, '2023-01-14 15:30:00');

-- Insert Sales (Weak Entity - 5 records)
INSERT IGNORE INTO Sales (SaleID, CustomerID, TransactionID, Subtotal, TotalAmount, PaymentStatusID, SaleDate) VALUES 
(1, 1, 1, 239.98, 249.98, 1, '2023-01-15 10:30:00'), -- $10 tax
(2, 2, 2, 89.99, 89.99, 1, '2023-01-16 14:15:00'),
(3, 3, 3, 154.98, 164.98, 3, '2023-01-17 11:45:00'), -- $10 tax, partial payment
(4, 4, 4, 289.97, 299.97, 1, '2023-01-18 16:20:00'), -- $10 tax
(5, NULL, 5, 54.97, 54.97, 1, '2023-01-19 09:10:00'); -- Walk-in customer

-- Insert Restocks (Weak Entity - 5 records)
INSERT IGNORE INTO Restocks (RestockID, SupplierID, TransactionID, Subtotal, TotalAmount, PaymentStatusID, RestockDate) VALUES 
(1, 1, 6, 450.00, 450.00, 1, '2023-01-10 08:00:00'),
(2, 2, 7, 260.00, 260.00, 2, '2023-01-11 09:30:00'),
(3, 3, 8, 300.00, 300.00, 1, '2023-01-12 10:45:00'),
(4, 4, 9, 80.00, 80.00, 1, '2023-01-13 14:00:00'),
(5, 5, 10, 225.00, 225.00, 3, '2023-01-14 15:30:00');

-- Insert SalesDetails (Weak Entity - 10 records)
INSERT IGNORE INTO SalesDetails (SaleDetailID, SaleID, ProductID, Quantity, SellingPrice) VALUES 
-- Sale 1
(1, 1, 1, 1, 89.99), -- Classic Black Frames
(2, 1, 2, 1, 129.99), -- Progressive Lenses
-- Sale 2
(3, 2, 1, 1, 89.99), -- Classic Black Frames
-- Sale 3
(4, 3, 3, 1, 149.99), -- Aviator Sunglasses
(5, 3, 5, 1, 14.99), -- Lens Cleaning Kit
-- Sale 4
(6, 4, 3, 2, 149.99), -- 2x Aviator Sunglasses
-- Sale 5
(7, 5, 4, 1, 39.99), -- Daily Contacts
(8, 5, 5, 1, 14.99), -- Lens Cleaning Kit
-- Additional sales to reach 10 records
(9, 1, 5, 1, 14.99), -- Added to first sale
(10, 4, 1, 1, 89.99); -- Added to fourth sale

-- Insert RestockDetails (Weak Entity - 10 records)
INSERT IGNORE INTO RestockDetails (RestockDetailID, RestockID, ProductID, Quantity, CostPrice) VALUES 
-- Restock 1
(1, 1, 1, 10, 45.00), -- 10x Classic Black Frames
-- Restock 2
(2, 2, 2, 4, 65.00), -- 4x Progressive Lenses
-- Restock 3
(3, 3, 3, 4, 75.00), -- 4x Aviator Sunglasses
-- Restock 4
(4, 4, 5, 10, 7.50), -- 10x Lens Cleaning Kit
-- Restock 5
(5, 5, 4, 10, 20.00), -- 10x Daily Contacts
(6, 5, 5, 5, 7.50), -- 5x Lens Cleaning Kit
-- Additional restocks to reach 10 records
(7, 1, 2, 2, 65.00), -- Added to first restock
(8, 2, 1, 1, 45.00), -- Added to second restock
(9, 3, 4, 1, 20.00), -- Added to third restock
(10, 4, 3, 1, 75.00); -- Added to fourth restock

-- Insert Payments (Weak Entity - 10 records)
INSERT IGNORE INTO Payments (PaymentID, TransactionID, TotalAmount, AmountPaid, PaymentDate, PaymentStatusID) VALUES 
-- For sales
(1, 1, 249.98, 249.98, '2023-01-15 10:35:00', 1),
(2, 2, 89.99, 89.99, '2023-01-16 14:20:00', 1),
(3, 3, 164.98, 100.00, '2023-01-17 11:50:00', 3),
(4, 4, 299.97, 299.97, '2023-01-18 16:25:00', 1),
(5, 5, 54.97, 54.97, '2023-01-19 09:15:00', 1),
-- For restocks
(6, 6, 450.00, 450.00, '2023-01-10 08:05:00', 1),
(7, 7, 260.00, 0.00, '2023-01-11 09:35:00', 2),
(8, 8, 300.00, 300.00, '2023-01-12 10:50:00', 1),
(9, 9, 80.00, 80.00, '2023-01-13 14:05:00', 1),
(10, 10, 225.00, 150.00, '2023-01-14 15:35:00', 3);

-- Insert PaymentMethods (Weak Entity - 10 records)
INSERT IGNORE INTO PaymentMethods (PaymentMethodID, PaymentID, MethodTypeID, Amount, Reference) VALUES 
-- Payment 1 (Credit Card)
(1, 1, 2, 249.98, 'CC-123456'),
-- Payment 2 (Cash)
(2, 2, 1, 89.99, NULL),
-- Payment 3 (Split payment - Debit Card and Cash)
(3, 3, 3, 80.00, 'DC-789012'),
(4, 3, 1, 20.00, NULL),
-- Payment 4 (Bank Transfer)
(5, 4, 4, 299.97, 'BT-345678'),
-- Payment 5 (Cash)
(6, 5, 1, 54.97, NULL),
-- Payment 6 (Bank Transfer)
(7, 6, 4, 450.00, 'BT-901234'),
-- Payment 7 (None - unpaid)
-- Payment 8 (Mobile Money)
(8, 8, 5, 300.00, 'MM-567890'),
-- Payment 9 (Cash)
(9, 9, 1, 80.00, NULL),
-- Payment 10 (Split payment - Bank Transfer and Credit Card)
(10, 10, 4, 100.00, 'BT-123789'),
(11, 10, 2, 50.00, 'CC-456123');

-- SECTION 4: FUNCTIONAL QUERIES

-- Query 1: Sales Report with Customer Information (INNER JOIN, ORDER BY, Aggregate)
-- Shows total sales by customer with their contact information
SELECT 
    c.CustomerID,
    CONCAT(c.FirstName, ' ', COALESCE(c.LastName, '')) AS CustomerName,
    c.PhoneNumber,
    COUNT(s.SaleID) AS NumberOfPurchases,
    SUM(s.TotalAmount) AS TotalSpent,
    MAX(s.SaleDate) AS LastPurchaseDate
FROM 
    Customers c
INNER JOIN 
    Sales s ON c.CustomerID = s.CustomerID
WHERE 
    s.PaymentStatusID IN (1, 3) -- Paid or Partial payments
GROUP BY 
    c.CustomerID, CustomerName, c.PhoneNumber
ORDER BY 
    TotalSpent DESC;

-- Query 2: Inventory Stock Levels with Category Info (LEFT JOIN, WHERE with math condition, LIKE)
-- Lists products that are below or near reorder level
SELECT 
    p.ProductID,
    p.ProductName,
    pc.CategoryName,
    p.CurrentStock,
    p.ReorderLevel,
    CONCAT(FLOOR((p.CurrentStock / p.ReorderLevel) * 100), '%') AS StockPercentage,
    CASE 
        WHEN p.CurrentStock < p.ReorderLevel THEN 'Order Now'
        WHEN p.CurrentStock <= p.ReorderLevel * 1.5 THEN 'Low Stock'
        ELSE 'Adequate'
    END AS StockStatus
FROM 
    Products p
LEFT JOIN 
    ProductCategories pc ON p.CategoryID = pc.CategoryID
WHERE 
    p.CurrentStock <= p.ReorderLevel * 1.5
    AND p.ProductName LIKE '%Frame%' OR p.ProductName LIKE '%Lens%'
ORDER BY 
    StockPercentage ASC;

-- Query 3: Supplier Restock Analysis (INNER JOIN, Aggregate with HAVING, NOT NULL)
-- Shows suppliers with their total restock amounts and average time between restocks
SELECT 
    s.SupplierID,
    CONCAT(s.FirstName, ' ', COALESCE(s.LastName, '')) AS SupplierName,
    COUNT(r.RestockID) AS NumberOfRestocks,
    SUM(r.TotalAmount) AS TotalRestockValue,
    AVG(rd.CostPrice) AS AverageItemCost,
    DATEDIFF(MAX(r.RestockDate), MIN(r.RestockDate)) / COUNT(r.RestockID) AS AvgDaysBetweenRestocks
FROM 
    Suppliers s
INNER JOIN 
    Restocks r ON s.SupplierID = r.SupplierID
INNER JOIN 
    RestockDetails rd ON r.RestockID = rd.RestockID
WHERE 
    r.PaymentStatusID IS NOT NULL
GROUP BY 
    s.SupplierID, SupplierName
HAVING 
    COUNT(r.RestockID) > 1
ORDER BY 
    TotalRestockValue DESC;

-- Query 4: Customer Purchase History with Product Details (Multiple INNER JOINs, Subquery)
-- Shows detailed purchase history for a specific customer
SELECT 
    s.SaleID,
    s.SaleDate,
    p.ProductName,
    pc.CategoryName,
    sd.Quantity,
    sd.SellingPrice,
    sd.Subtotal,
    pmt.MethodName AS PaymentMethod,
    pm.Amount AS PaymentAmount,
    ps.StatusName AS PaymentStatus
FROM 
    Sales s
INNER JOIN 
    SalesDetails sd ON s.SaleID = sd.SaleID
INNER JOIN 
    Products p ON sd.ProductID = p.ProductID
INNER JOIN 
    ProductCategories pc ON p.CategoryID = pc.CategoryID
LEFT JOIN 
    Payments pay ON s.TransactionID = pay.TransactionID
LEFT JOIN 
    PaymentMethods pm ON pay.PaymentID = pm.PaymentID
LEFT JOIN 
    PaymentMethodTypes pmt ON pm.MethodTypeID = pmt.MethodTypeID
LEFT JOIN 
    PaymentStatuses ps ON pay.PaymentStatusID = ps.PaymentStatusID
WHERE 
    s.CustomerID = 1  -- Specific customer
ORDER BY 
    s.SaleDate DESC, p.ProductName;

-- Query 5: Monthly Sales Report (CTE, Date functions, Aggregate)
-- Shows monthly sales totals with comparisons
WITH MonthlySales AS (
    SELECT 
        DATE_FORMAT(s.SaleDate, '%Y-%m') AS Month,
        SUM(s.TotalAmount) AS TotalSales,
        COUNT(DISTINCT s.CustomerID) AS UniqueCustomers,
        COUNT(s.SaleID) AS NumberOfSales
    FROM 
        Sales s
    WHERE 
        s.PaymentStatusID = 1  -- Only paid sales
    GROUP BY 
        DATE_FORMAT(s.SaleDate, '%Y-%m')
)
SELECT 
    Month,
    TotalSales,
    UniqueCustomers,
    NumberOfSales,
    TotalSales / NumberOfSales AS AverageSaleValue,
    LAG(TotalSales) OVER (ORDER BY Month) AS PreviousMonthSales,
    TotalSales - LAG(TotalSales) OVER (ORDER BY Month) AS MonthOverMonthChange,
    (TotalSales - LAG(TotalSales) OVER (ORDER BY Month)) / LAG(TotalSales) OVER (ORDER BY Month) * 100 AS PercentChange
FROM 
    MonthlySales
ORDER BY 
    Month;

-- Query 6: Payment Method Analysis (INNER JOIN, Aggregate with FILTER)
-- Analyzes payment methods usage and performance
SELECT 
    pmt.MethodTypeID,
    pmt.MethodName,
    COUNT(pm.PaymentMethodID) AS NumberOfPayments,
    SUM(pm.Amount) AS TotalAmountProcessed,
    AVG(pm.Amount) AS AveragePaymentAmount,
    SUM(CASE WHEN pay.PaymentStatusID = 1 THEN pm.Amount ELSE 0 END) AS TotalSuccessfulAmount,
    SUM(CASE WHEN pay.PaymentStatusID = 1 THEN 1 ELSE 0 END) AS SuccessfulPayments,
    COUNT(pm.PaymentMethodID) - SUM(CASE WHEN pay.PaymentStatusID = 1 THEN 1 ELSE 0 END) AS FailedPayments,
    ROUND((SUM(CASE WHEN pay.PaymentStatusID = 1 THEN 1 ELSE 0 END) / COUNT(pm.PaymentMethodID)) * 100, 2) AS SuccessRate
FROM 
    PaymentMethodTypes pmt
LEFT JOIN 
    PaymentMethods pm ON pmt.MethodTypeID = pm.MethodTypeID
LEFT JOIN 
    Payments pay ON pm.PaymentID = pay.PaymentID
GROUP BY 
    pmt.MethodTypeID, pmt.MethodName
HAVING 
    COUNT(pm.PaymentMethodID) > 0
ORDER BY 
    TotalAmountProcessed DESC;

-- Query 7: Customer Segmentation by Spending (Subquery, Mathematical Conditions)
-- Segments customers based on their spending patterns
WITH CustomerSpending AS (
    SELECT 
        c.CustomerID,
        CONCAT(c.FirstName, ' ', COALESCE(c.LastName, '')) AS CustomerName,
        COUNT(s.SaleID) AS NumberOfPurchases,
        SUM(s.TotalAmount) AS TotalSpent,
        AVG(s.TotalAmount) AS AveragePurchaseValue,
        MAX(s.SaleDate) AS LastPurchaseDate,
        DATEDIFF(CURRENT_DATE, MAX(s.SaleDate)) AS DaysSinceLastPurchase
    FROM 
        Customers c
    LEFT JOIN 
        Sales s ON c.CustomerID = s.CustomerID
    WHERE 
        s.PaymentStatusID = 1  -- Only paid sales
    GROUP BY 
        c.CustomerID, CustomerName
)
SELECT 
    CustomerID,
    CustomerName,
    NumberOfPurchases,
    TotalSpent,
    AveragePurchaseValue,
    LastPurchaseDate,
    DaysSinceLastPurchase,
    CASE 
        WHEN TotalSpent = 0 THEN 'Inactive'
        WHEN TotalSpent > 500 THEN 'VIP'
        WHEN TotalSpent > 200 THEN 'Loyal'
        WHEN DaysSinceLastPurchase > 90 THEN 'Lapsing'
        WHEN DaysSinceLastPurchase <= 30 AND NumberOfPurchases > 1 THEN 'Active Frequent'
        ELSE 'Active'
    END AS CustomerSegment
FROM 
    CustomerSpending
ORDER BY 
    TotalSpent DESC;
