# Podstawy baz danych
Dzień i godz zajęć: poniedziałek 11:30 

Nr zespołu: 22

Autorzy: Adrian Januszonek, Mateusz Pichlak, Adam Wójcik

Link do repozytorium git: https://github.com/merkulia/bazydanych

--- 

## 1. Wymagania i funkcje systemu

Baza danych dla firmy zajmującej się produkcją i sprzedażą mebli.

### Zarządzanie ofertą i produkcją

- System umożliwia zarządzanie kategoriami i modelami produktów znajdujących się w asortymencie.
- System umożliwia zarządzanie kategoriami i częściami wykorzystywanymi w produkcji.
- System umożliwia definiowanie składu poszczególnych modeli produktów, określając wymagane części oraz ich ilości.
- System umożliwia określanie kosztów jednostkowych oraz czasu potrzebnego na wyprodukowanie poszczególnych modeli.
- System umożliwia zarządzanie dostawcami oraz rejestrowanie zakupów części, uwzględniając ich ceny, rabaty i terminy dostaw.

### Zarządzanie magazynem

- System umożliwia zarządzanie magazynami oraz przechowywanymi w nich produktami i częściami.
- System umożliwia rejestrowanie operacji magazynowych, takich jak przyjęcia, wydania i rezerwacje produktów oraz części.
- System umożliwia kontrolowanie aktualnych stanów magazynowych oraz dostępności produktów i części.
- System umożliwia rejestrowanie historii zmian stanów magazynowych.

### Zarządzanie klientami i zamówieniami

- System umożliwia rejestrowanie i zarządzanie danymi klientów indywidualnych oraz firmowych.
- System umożliwia składanie zamówień na produkty dostępne w magazynie oraz produkty wymagające wyprodukowania.
- System umożliwia przydzielanie indywidualnych rabatów do składanych zamówień.
- System umożliwia kontrolowanie statusów i postępu realizacji zamówień.
- System umożliwia częściową realizację zamówień, z uwzględnieniem możliwości dostarczania produktów w kilku etapach.
- System umożliwia obsługę płatności za złożone zamówienia.

### Planowanie i realizacja produkcji

- System umożliwia określanie zapotrzebowania na produkcję na podstawie zamówień klientów oraz aktualnych stanów magazynowych.
- System umożliwia planowanie produkcji produktów, których brakuje w magazynie.
- System umożliwia określanie zapotrzebowania na części niezbędne do realizacji planowanej produkcji.
- System umożliwia szacowanie czasu i terminów realizacji produkcji z uwzględnieniem dostępnych możliwości produkcyjnych.
- System umożliwia aktualizowanie harmonogramu produkcji w przypadku wystąpienia awarii lub innych nieprzewidzianych opóźnień.
- System umożliwia dostosowywanie planu realizacji zamówień do ograniczeń magazynowych i produkcyjnych.

### Analityka i raportowanie

- System umożliwia generowanie raportów dotyczących jednostkowych kosztów produkcji oraz kosztów produkcji poszczególnych grup produktów w ujęciu miesięcznym, kwartalnym i rocznym.
- System umożliwia generowanie raportów dotyczących bieżących stanów magazynowych oraz produktów zaplanowanych do produkcji.
- System umożliwia przeglądanie historii zamówień klientów, uwzględniając przydzielone rabaty i wybrane przedziały czasu.
- System umożliwia generowanie raportów dla kadry zarządzającej dotyczących sprzedaży grup produktów oraz kosztów produkcji w ujęciu tygodniowym i miesięcznym.
- System umożliwia generowanie raportów dotyczących planowanej produkcji poszczególnych produktów w wybranych przedziałach czasu.

### Użytkownicy systemu

1. Członek zarządu - ma dostęp do wszystkich funkcji systemu, oprócz:
	- modyfikacji historii zamówień;
	- rejestrowania operacji magazynowych.
2. Pośredni kierownik - ma dostęp do wszystkich funkcji systemu, oprócz:
	- modyfikacji cen i katalogu produktów;
	- modyfikacji historii zamówień;
	- przeglądania raportów przeznaczonych dla zarządu.
3. Handlowiec - ma dostęp do:
	- kontroli nad klientami i zamówieniami;
	- sprawdzanie asortymentu i dostępności produktów;
	- estymacji czasowej wykonania zamówienia.

## 2. Baza danych

### Schemat bazy danych

![Schemat tabel bazy wyświetlony w SSMS](./diagram.png)

### Opis poszczególnych tabel

#### product_category
Każdy wpis reprezentuje kategorię produktów (np. "biurka", "fotele")

```sql
CREATE TABLE product_category (
    ID INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    Description NVARCHAR(1000) NULL,
  
    CONSTRAINT PK_ProductCategory
        PRIMARY KEY (ID)
);
```

#### product_model
Każdy wpis reprezentuje konkretny model mebla (np. "regał na książki BILLY 40x28x106cm")

```sql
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
        CHECK (Unit_Price >= 0), -- ujemne ceny nie mają sensu

    CONSTRAINT CK_ProductModel_ManufacturingTime
        CHECK (Manufacturing_Time > 0) -- niedodatnie czasy wykonania nie mają sensu
);
```

#### part_category
Każdy wpis reprezentuje kategorię części (np. "metalowe", "drewniane")

```sql
CREATE TABLE part_category (
    ID INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    Description NVARCHAR(1000) NULL,
  
    CONSTRAINT PK_PartCategory
        PRIMARY KEY (ID)
);
```

#### part
Każdy wpis reprezentuje konkretny rodzaj części (np. "śruba M2 3mm")

```sql
CREATE TABLE part(
    ID INT IDENTITY(1,1) NOT NULL,
    Category_ID INT NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    Description NVARCHAR(1000) NULL,
    Unit_Price DECIMAL(9, 2) NOT NULL,
    Shipment_Time INT NOT NULL, -- czas w dniach potrzebny na dostarczenie części od dostawcy

    CONSTRAINT PK_Part
        PRIMARY KEY (ID),

    CONSTRAINT FK_Part_Category
        FOREIGN KEY (Category_ID)
        REFERENCES part_category(ID),

    
    CONSTRAINT CK_Part_UnitPrice
        CHECK (Unit_Price >= 0), -- ujemne ceny nie mają sensu

    CONSTRAINT CK_Part_ShipmentTime
        CHECK (Shipment_Time > 0) -- niedodatnie czasy dostawy nie mają sensu
);
```

#### model_part_requirements
Każdy wpis reprezentuje wymaganie jakiejś ilości jakiegoś rodzaju części do produkcji jakiegoś rodzaju mebla; wiele do wielu między modelami a częściami (np. "Fotel MARKUS wymaga 6 śrub M8 20mm").

```sql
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
        CHECK (Amount > 0) -- niedodatnie wymagania części nie mają sensu
);
```

#### supplier
Każdy wpis reprezentuje jednego dostawcę części (np. "Złomex sp. z o.o.")

```sql
CREATE TABLE supplier (
    ID INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    Contact_Info NVARCHAR(100) NOT NULL,
    Address NVARCHAR(1000) NOT NULL,

    CONSTRAINT PK_Supplier
        PRIMARY KEY (ID)
);
```

#### part_purchase_history
Każdy wpis reprezentuje jedno złożone przez firmę zamówienie na części.

```sql
CREATE TABLE part_purchase_history (
    ID INT IDENTITY(1,1) NOT NULL,
    Part_ID INT NOT NULL,
    Supplier_ID INT NOT NULL,
    Amount INT NOT NULL,
    Unit_Price DECIMAL(18, 2) NOT NULL,
    Discount DECIMAL(5, 2) NOT NULL,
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
        CHECK (Amount > 0), -- zamówienie na niedodatnią liczbę części nie ma sensu

    CONSTRAINT CK_PartPurchaseHistory_Discount
        CHECK (Discount >= 0 AND Discount <= 1), -- rabat wyrażony jako ułamek ceny

    CONSTRAINT CK_PartPurchaseHistory_CompletionDate
        CHECK (Completion_Date IS NULL OR Completion_Date >= Order_Date), -- jeżeli jest ustawiona, to data ukończenia musi nastąpić po dacie złożenia

    CONSTRAINT CK_PartPurchaseHistory_UnitPrice
        CHECK (Unit_Price >= 0) -- ujemna cena nie ma sensu
);
```

#### warehouse_data
Tabela z jednym wpisem reprezentującym pojemność magazynu firmy. Przyjmujemy uproszczony model, w którym magazyn może po prostu przechować konkretne liczby części i produktów, niezależnie od ich rozmiarów.

```sql
CREATE TABLE warehouse_data (
    ID INT IDENTITY(1,1) NOT NULL,
    Product_Capacity INT NOT NULL,
    Part_Capacity INT NOT NULL,

    CONSTRAINT PK_Warehouse
        PRIMARY KEY (ID)
);
```

#### warehouse_inventory
Każdy wpis reprezentuje stan jakiejś części (lub produktu) w magazynie. Dla każdego przedmiotu określone są liczba sztuk fizycznie znajdująca się w magazynie, nie większa od niej liczba sztuk zarezerwowanych oraz pożądany stan produkcyjny (ustalony odgórnie np. na podstawie analizy historycznej sprzedaży).

```sql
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
```

Co ważne, w tej tabeli istnieją indeksy.
```sql
CREATE UNIQUE INDEX UX_WarehouseInventory_Product
ON warehouse_inventory(Product_ID)
WHERE Product_ID IS NOT NULL;

CREATE UNIQUE INDEX UX_WarehouseInventory_Part
ON warehouse_inventory(Part_ID)
WHERE Part_ID IS NOT NULL;
```

#### warehouse_change_history
Każdy wpis reprezentuje działanie zmieniające stan magazynu; wiele do wielu między magazynami a przedmiotami (np. "w magazynie na Fabrycznej zarezerwowano 15 sztuk biurka MICKE")

```sql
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
            OR (Product_ID IS NOT NULL AND Part_ID IS NULL)), -- wpis musi dotyczyć albo produktu, albo części. nie może dotyczyć obu, ani żadnego.

    CONSTRAINT CK_WarehouseChangeHistory_OperationType
        CHECK (Operation_Type IN ('ADD', 'REMOVE', 'RESERVE', 'UNRESERVE')) -- dozwolone działania
);
```

#### employee
Każdy wpis reprezentuje pracownika fabryki. Łączna liczba dostępnych pracowników jest podstawą określania możliwości produkcyjnych.

```sql
CREATE TABLE employee (
    ID INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    Availability BIT NOT NULL,

    CONSTRAINT PK_Employee
        PRIMARY KEY (ID)
);
```

#### customer
Każdy wpis reprezentuje jednego klienta.

```sql
CREATE TABLE customer (
    ID INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    Contact_Info NVARCHAR(100) NOT NULL,
    Address NVARCHAR(1000) NOT NULL,
    Customer_Type CHAR(1) NOT NULL,

    CONSTRAINT PK_Customer
        PRIMARY KEY (ID),

    CONSTRAINT CK_Customer_Type
        CHECK (Customer_Type IN ('I', 'F')) -- dozwolony rodzaj klienta: indywidualny lub firma
);
```

#### shop_order
Każdy wpis reprezentuje jedno zamówienie w sklepie firmy.

```sql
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
        CHECK (Status IN ('P', 'CO', 'CA')), -- dozwolone stany: Pending, Completed, Cancelled

    CONSTRAINT CK_Order_CompletionDate
        CHECK (Completion_Date IS NULL OR Completion_Date >= Order_Date), -- jeżeli jest ustawiona, to data ukończenia musi nastąpić po dacie złożenia
        
    CONSTRAINT CK_Order_Deadline
        CHECK (Deadline IS NULL OR Deadline > Order_Date)
);
```

#### order_details
Każdy wpis reprezentuje jeden składnik zamówienia w sklepie; jedno do wielu między zamówieniami a składnikami.

```sql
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
```

#### production_schedule
Każdy wpis opisuje pracę jednego pracownika fabryki nad jednym modelem produktu w ramach jednej zmiany.

```sql
CREATE TABLE production_schedule (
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
```

## 3.  Widoki, procedury/funkcje, triggery 

### Widoki

Nic jeszcze nie mamy. Docelowo planujemy widoki:
- jednostkowych i okresowych kosztów produkcji różnych produktów/kategorii
- stanu zawartości magazynów
- trwających zamówień
- historii zamówień klienta
- okresowych historii sprzedaży różnych produktów/kategorii
- trwającej produkcji

### Procedury/funkcje

Nic jeszcze nie mamy. Docelowo będą to procedury aktualizacji stanów magazynowych, tworzenia i realizowania zamówień.

### Triggery

Nic jeszcze nie mamy.

## 4. Inne

Uprawnienia nie są jeszcze zaimplementowane, ale przewidywane role są takie, jak opisano we wstępie.
