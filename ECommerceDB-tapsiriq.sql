USE master;
GO
IF DB_ID(N'ECommerceDB') IS NOT NULL
BEGIN
    ALTER DATABASE ECommerceDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ECommerceDB;
END
GO
CREATE DATABASE ECommerceDB;
GO
USE ECommerceDB;
GO

CREATE TABLE Categories (
    Id   INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Products (
    Id         INT IDENTITY(1,1) PRIMARY KEY,
    Name       NVARCHAR(100) NOT NULL,
    Price      DECIMAL(10,2) NOT NULL CHECK (Price > 0),
    StockCount INT NOT NULL CHECK (StockCount >= 0),
    CategoryId INT FOREIGN KEY REFERENCES Categories(Id),
    CreatedAt  DATETIME2 DEFAULT SYSDATETIME()
);

CREATE TABLE Customers (
    Id        INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50)  NOT NULL,
    LastName  NVARCHAR(50)  NOT NULL,
    Email     NVARCHAR(150) NOT NULL UNIQUE,
    Phone     NVARCHAR(20)  NULL,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME()
);

CREATE TABLE Orders (
    Id          INT IDENTITY(1,1) PRIMARY KEY,
    CustomerId  INT FOREIGN KEY REFERENCES Customers(Id),
    OrderDate   DATETIME2 DEFAULT SYSDATETIME(),
    Status      NVARCHAR(30)  NOT NULL,
    TotalAmount DECIMAL(10,2) NOT NULL CHECK (TotalAmount >= 0)
);

CREATE TABLE OrderItems (
    Id        INT IDENTITY(1,1) PRIMARY KEY,
    OrderId   INT FOREIGN KEY REFERENCES Orders(Id),
    ProductId INT FOREIGN KEY REFERENCES Products(Id),
    Quantity  INT NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice > 0)
);

CREATE TABLE Payments (
    Id            INT IDENTITY(1,1) PRIMARY KEY,
    OrderId       INT UNIQUE FOREIGN KEY REFERENCES Orders(Id),
    Amount        DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    PaymentDate   DATETIME2 DEFAULT SYSDATETIME(),
    PaymentMethod NVARCHAR(30) NOT NULL,
    PaymentStatus NVARCHAR(30) NOT NULL
);
GO

INSERT INTO Categories (Name) VALUES
(N'Elektronika'), (N'Geyim'), (N'Kitablar'), (N'Ev əşyaları'), (N'İdman');

INSERT INTO Products (Name, Price, StockCount, CategoryId) VALUES
(N'Noutbuk Lenovo',      1450.00,  8, 1),
(N'Smartfon Samsung',     899.99, 15, 1),
(N'Qulaqlıq',              59.90, 40, 1),
(N'Klaviatura',            45.00,  5, 1),
(N'Kişi köynəyi',          35.00, 30, 2),
(N'Cins şalvar',           65.00, 20, 2),
(N'Qış gödəkçəsi',        180.00,  7, 2),
(N'İdman ayaqqabısı',     120.00, 12, 5),
(N'SQL Server kitabı',     25.00, 50, 3),
(N'C# proqramlaşdırma',    32.50,  3, 3),
(N'Əli və Nino',           15.00, 60, 3),
(N'Çaydan',                40.00, 25, 4),
(N'Tozsoran',             250.00,  6, 4),
(N'Masa lampası',          28.00, 18, 4),
(N'Futbol topu',           30.00, 35, 5),
(N'Hantel dəsti',          95.00,  9, 5),
(N'Yoga xalçası',          22.00, 14, 5);

INSERT INTO Customers (FirstName, LastName, Email, Phone) VALUES
(N'Əli',   N'Məmmədov',  N'ali.m@gmail.com',      N'+994501234567'),
(N'Leyla', N'Hüseynova', N'leyla.h@code.edu.az',  N'+994551234567'),
(N'Rauf',  N'Əliyev',    N'rauf.aliyev@mail.ru',  NULL),
(N'Nigar', N'Qasımova',  N'nigar.q@outlook.com',  N'+994701234567'),
(N'Tural', N'İsmayılov', N'tural.i@code.edu.az',  N'+994771234567'),
(N'Aysel', N'Kərimova',  N'aysel.k@yahoo.com',    NULL);

INSERT INTO Orders (CustomerId, OrderDate, Status, TotalAmount) VALUES
(1, DATEADD(DAY,  -2, SYSDATETIME()), N'Delivered',  0),
(1, DATEADD(DAY, -10, SYSDATETIME()), N'Shipped',    0),
(2, DATEADD(DAY, -45, SYSDATETIME()), N'Delivered',  0),
(3, DATEADD(DAY,  -5, SYSDATETIME()), N'Processing', 0),
(4, DATEADD(DAY, -60, SYSDATETIME()), N'Delivered',  0),
(5, DATEADD(DAY, -20, SYSDATETIME()), N'Pending',    0),
(1, DATEADD(DAY, -90, SYSDATETIME()), N'Delivered',  0),
(2, DATEADD(DAY,  -1, SYSDATETIME()), N'Pending',    0);

INSERT INTO OrderItems (OrderId, ProductId, Quantity, UnitPrice) VALUES
(1,  2, 1,  899.99), (1,  3, 2,  59.90),
(2,  9, 3,   25.00), (2, 10, 1,  32.50),
(3,  5, 2,   35.00), (3,  6, 1,  65.00),
(4,  1, 1, 1450.00), (4,  4, 1,  45.00),
(5, 12, 1,   40.00), (5, 13, 1, 250.00),
(6,  8, 1,  120.00), (6, 15, 2,  30.00),
(7,  3, 3,   59.90), (7,  7, 1, 180.00),
(8,  9, 2,   25.00), (8,  3, 1,  59.90);

UPDATE o
SET o.TotalAmount = (SELECT SUM(oi.Quantity * oi.UnitPrice)
                     FROM OrderItems oi
                     WHERE oi.OrderId = o.Id)
FROM Orders o;

INSERT INTO Payments (OrderId, Amount, PaymentMethod, PaymentStatus) VALUES
(1, 1019.79, N'Card',   N'Completed'),
(2,  107.50, N'Cash',   N'Completed'),
(3,  135.00, N'Card',   N'Completed'),
(4, 1495.00, N'Online', N'Pending'),
(5,  290.00, N'Card',   N'Completed'),
(7,  359.70, N'Online', N'Completed');
GO

SELECT * FROM Categories;
SELECT * FROM Products;
SELECT * FROM Customers;
SELECT * FROM Orders;
SELECT * FROM OrderItems;
SELECT * FROM Payments;
GO

UPDATE Products
SET Price = 1200
WHERE Id = 2;

UPDATE Customers
SET Phone = N'+994 55 555 55 55'
WHERE Id = 2;

UPDATE Products
SET StockCount = StockCount + 5
WHERE Id = 2;

UPDATE Orders
SET Status = N'Legv edildi'
WHERE Id = 2;
GO

BEGIN TRY
    DELETE FROM Products WHERE Id = 2;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH
GO

ALTER TABLE Products ADD IsActive BIT NOT NULL DEFAULT 1;
GO

UPDATE Products
SET IsActive = 0
WHERE Id = 2;

DELETE FROM Products WHERE Id = 17;
GO

SELECT * FROM Products;
SELECT * FROM Customers WHERE Id = 2;
SELECT * FROM Orders WHERE Id = 2;
GO

SELECT * FROM Products;

SELECT Name, Price FROM Products;

SELECT * FROM Products WHERE Price > 100;
GO
