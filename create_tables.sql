CREATE TABLE product_category (
    ID INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    Description NVARCHAR(1000) NULL,

    CONSTRAINT PK_ProductCategory
        PRIMARY KEY (ID)
);

CREATE TABLE product_model (
    ID INT IDENTITY(1,1) NOT NULL,
    Category_ID INT NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    Description NVARCHAR(1000) NULL,
    Unit_Price DECIMAL(9, 2) NOT NULL,
    Manufacturing_Time INT NOT NULL, -- czas w godzinach potrzebny do wyprodukowania jednego produktu


    CONSTRAINT PK_ProductModel
        PRIMARY KEY (ID),

    CONSTRAINT FK_ProductModel_Category
        FOREIGN KEY (Category_ID)
        REFERENCES product_category(ID),

    CONSTRAINT CK_ProductModel_UnitPrice
        CHECK (Unit_Price >= 0),

    CONSTRAINT CK_ProductModel_ManufacturingTime
        CHECK (Manufacturing_Time > 0)
);

CREATE TABLE part_category (
    ID INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    Description NVARCHAR(1000) NULL,

    CONSTRAINT PK_PartCategory
        PRIMARY KEY (ID)
);

CREATE TABLE part(
    ID INT IDENTITY(1,1) NOT NULL,
    Category_ID INT NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    Description NVARCHAR(1000) NULL,
    Unit_Price DECIMAL(9, 2) NOT NULL,
    Shipment_Time INT NOT NULL, -- ilość dni potrzebna na dostarczenie części od dostawcy

    CONSTRAINT PK_Part
        PRIMARY KEY (ID),

    CONSTRAINT FK_Part_Category
        FOREIGN KEY (Category_ID)
        REFERENCES part_category(ID),


    CONSTRAINT CK_Part_UnitPrice
        CHECK (Unit_Price >= 0),

    CONSTRAINT CK_Part_ShipmentTime
        CHECK (Shipment_Time > 0)
);

CREATE TABLE model_part_requirements (
    Product_ID INT NOT NULL,
    Part_ID INT NOT NULL,
    Amount INT NOT NULL,

    CONSTRAINT PK_ModelPartRequirement
        PRIMARY KEY (Product_ID, Part_ID),

    CONSTRAINT FK_ModelPartRequirement_Model
        FOREIGN KEY (Product_ID)
        REFERENCES product_model(ID),

    CONSTRAINT FK_ModelPartRequirement_Part
        FOREIGN KEY (Part_ID)
        REFERENCES part(ID),

    CONSTRAINT CK_ModelPartRequirement_Amount
        CHECK (Amount > 0)
);

CREATE TABLE supplier (
    ID INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    Contact_Info NVARCHAR(100) NOT NULL,
    Address NVARCHAR(1000) NOT NULL,

    CONSTRAINT PK_Supplier
        PRIMARY KEY (ID)
);

CREATE TABLE part_purchase_history (
    ID INT IDENTITY(1,1) NOT NULL,
    Part_ID INT NOT NULL,
    Supplier_ID INT NOT NULL,
    Amount INT NOT NULL,
    Unit_Price DECIMAL(9, 2) NOT NULL,
    Discount DECIMAL(5, 4) NOT NULL,
    Order_Date DATETIME NOT NULL,
    Completion_Date DATETIME NULL,

    CONSTRAINT PK_PartPurchaseHistory
        PRIMARY KEY (ID),

    CONSTRAINT FK_PartPurchaseHistory_Part
        FOREIGN KEY (Part_ID)
        REFERENCES part(ID),

    CONSTRAINT FK_PartPurchaseHistory_Supplier
        FOREIGN KEY (Supplier_ID)
        REFERENCES supplier(ID),

    CONSTRAINT CK_PartPurchaseHistory_Amount
        CHECK (Amount > 0),

    CONSTRAINT CK_PartPurchaseHistory_Discount
        CHECK (Discount >= 0 AND Discount <= 1),

    CONSTRAINT CK_PartPurchaseHistory_CompletionDate
        CHECK (Completion_Date IS NULL OR Completion_Date >= Order_Date),

    CONSTRAINT CK_PartPurchaseHistory_UnitPrice
        CHECK (Unit_Price >= 0)
);

CREATE TABLE warehouse_data (
    ID INT IDENTITY(1,1) NOT NULL,
    Product_Capacity INT NOT NULL,
    Part_Capacity INT NOT NULL,

    CONSTRAINT PK_Warehouse
        PRIMARY KEY (ID)
);

CREATE TABLE warehouse_inventory (
    ID INT IDENTITY(1,1) NOT NULL,
    Product_ID INT NULL,
    Part_ID INT NULL,

    Amount INT NOT NULL,
    Reserved_Amount INT NOT NULL,
    Preferred_Minimal_Amount INT NOT NULL,

    CONSTRAINT PK_WarehouseInventory
        PRIMARY KEY (ID),

    CONSTRAINT FK_WarehouseInventory_Part
        FOREIGN KEY (Part_ID)
        REFERENCES part(ID),

    CONSTRAINT FK_WarehouseInventory_Model
        FOREIGN KEY (Product_ID)
        REFERENCES product_model(ID),

    CONSTRAINT CK_WarehouseInventory_Amount
        CHECK (Amount >= 0),

    CONSTRAINT CK_WarehouseInventory_ReservedAmount
        CHECK (Reserved_Amount >= 0),

    CONSTRAINT CK_WarehouseInventory_PreferredMinimalAmount
        CHECK (Preferred_Minimal_Amount >= 0),

    CONSTRAINT CK_WarehouseInventory_ReservedAmount_LessThanAmount
        CHECK (Reserved_Amount <= Amount),

    CONSTRAINT CK_WarehouseInventory_ExactlyOneNotNull
        CHECK ((Product_ID IS NULL AND Part_ID IS NOT NULL)
            OR (Product_ID IS NOT NULL AND Part_ID IS NULL))
);
CREATE UNIQUE INDEX UX_WarehouseInventory_Product
ON warehouse_inventory(Product_ID)
WHERE Product_ID IS NOT NULL;

CREATE UNIQUE INDEX UX_WarehouseInventory_Part
ON warehouse_inventory(Part_ID)
WHERE Part_ID IS NOT NULL;

CREATE TABLE warehouse_change_history (
    ID INT IDENTITY(1,1) NOT NULL,
    Product_ID INT NULL,
    Part_ID INT NULL,
    Date DATETIME NOT NULL,
    Operation_Type NVARCHAR(50) NOT NULL,
    Amount INT NOT NULL,

    CONSTRAINT PK_WarehouseChangeHistory
        PRIMARY KEY (ID),

    CONSTRAINT FK_WarehouseChangeHistory_Part
        FOREIGN KEY (Part_ID)
        REFERENCES part(ID),

    CONSTRAINT FK_WarehouseChangeHistory_Model
        FOREIGN KEY (Product_ID)
        REFERENCES product_model(ID),

    CONSTRAINT CK_WarehouseChangeHistory_Amount
        CHECK (Amount > 0), -- operacja na 0 elementach nie ma sensu

    CONSTRAINT CK_WarehouseChangeHistory_AtLeastOneNotNull
        CHECK ((Product_ID IS NULL AND Part_ID IS NOT NULL)
            OR (Product_ID IS NOT NULL AND Part_ID IS NULL)),

    CONSTRAINT CK_WarehouseChangeHistory_OperationType
        CHECK (Operation_Type IN ('ADD', 'REMOVE', 'RESERVE', 'UNRESERVE'))
);

CREATE TABLE employee ( -- moc przerobowa fabryki to liczba dostępnych pracowników * 8h per dzień
    ID INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    Availability BIT NOT NULL,

    CONSTRAINT PK_Employee
        PRIMARY KEY (ID)
);

CREATE TABLE customer (
    ID INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    Contact_Info NVARCHAR(100) NOT NULL,
    Address NVARCHAR(1000) NOT NULL,
    Customer_Type CHAR(1) NOT NULL,

    CONSTRAINT PK_Customer
        PRIMARY KEY (ID),

    CONSTRAINT CK_Customer_Type
        CHECK (Customer_Type IN ('I', 'F'))
);

CREATE TABLE shop_order (
    ID INT IDENTITY(1,1) NOT NULL,
    Customer_ID INT NOT NULL,
    Order_Date DATETIME NOT NULL,
    Completion_Date DATETIME NULL,
    Status NVARCHAR(5) NOT NULL,
    Deadline DATETIME NULL,

    CONSTRAINT PK_Order
        PRIMARY KEY (ID),

    CONSTRAINT FK_Order_Customer
        FOREIGN KEY (Customer_ID)
        REFERENCES customer(ID),

    CONSTRAINT CK_Order_Status
        CHECK (Status IN ('P', 'CO', 'CA')),

    CONSTRAINT CK_Order_CompletionDate
        CHECK (Completion_Date IS NULL OR Completion_Date >= Order_Date),

    CONSTRAINT CK_Order_Deadline
        CHECK (Deadline IS NULL OR Deadline > Order_Date),
);

CREATE TABLE order_details (
    Order_ID INT NOT NULL,
    Product_ID INT NOT NULL,
    Amount INT NOT NULL,
    Unit_Price DECIMAL(9, 2) NOT NULL,
    Discount DECIMAL(5, 4) NOT NULL,
    Status NVARCHAR(5) NOT NULL,

    CONSTRAINT PK_OrderDetail
        PRIMARY KEY (Order_ID, Product_ID),

    CONSTRAINT FK_OrderDetail_Order
        FOREIGN KEY (Order_ID)
        REFERENCES shop_order(ID),

    CONSTRAINT FK_OrderDetail_Product
        FOREIGN KEY (Product_ID)
        REFERENCES product_model(ID),

    CONSTRAINT CK_OrderDetail_Amount
        CHECK (Amount > 0),

    CONSTRAINT CK_OrderDetail_UnitPrice
        CHECK (Unit_Price >= 0),


    CONSTRAINT CK_Order_Details_Status
        CHECK (Status IN ('P', 'CO', 'CA')),

    CONSTRAINT CK_Order_Details_Discount
        CHECK (Discount >= 0 AND Discount <= 1)
);

CREATE TABLE production_schedule ( -- będzie jednocześnie służyło jako historia, ponieważ ma wszystkie potrzebne dane, wystarczy nie usuwać wpisów
    ID INT IDENTITY(1,1) NOT NULL,
    Product_ID INT NOT NULL,
    Start_Date DATETIME NOT NULL,
    End_Date DATETIME NOT NULL,
    Employee_ID INT NOT NULL,

    CONSTRAINT PK_ProductionSchedule
        PRIMARY KEY (ID),

    CONSTRAINT FK_ProductionSchedule_Product
        FOREIGN KEY (Product_ID)
        REFERENCES product_model(ID),

    CONSTRAINT FK_ProductionSchedule_Employee
        FOREIGN KEY (Employee_ID)
        REFERENCES employee(ID),

    CONSTRAINT CK_ProductionSchedule_EndDate
        CHECK (End_Date >= Start_Date)
);
