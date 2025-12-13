## 1. Ненормалізована форма (UNF)

Початкова таблиця:

| OrderID | CustomerName      | CustomerPhone | Products                         |
|--------|-------------------|---------------|----------------------------------|
| 101    | Ivan Petrenko     | 380501112233 | Jacket, T-Shirt, Sneakers       |
| 102    | Maria Shevchenko  | 380671234567 | Dress, Hoodie                    |


## 2. Функціональні залежності

- OrderID → CustomerName, CustomerPhone, Products  
- CustomerPhone → CustomerName  
- Products залежать від OrderID (замовлення)


## 3. Приведення до 1НФ

Розбиваємо список товарів на окремі рядки:

### Orders (1НФ)

| OrderID | CustomerName     | CustomerPhone |
|---------|------------------|---------------|
| 101     | Ivan Petrenko    | 380501112233 |
| 102     | Maria Shevchenko | 380671234567 |

### OrderProducts (1НФ)

| OrderID | ProductName |
|---------|-------------|
| 101     | Jacket      |
| 101     | T-Shirt     |
| 101     | Sneakers    |
| 102     | Dress       |
| 102     | Hoodie      |


## 4. Приведення до 2НФ

Створюємо окрему таблицю клієнтів:

### Customers

| CustomerID | CustomerName     | CustomerPhone |
|------------|------------------|---------------|
| 1          | Ivan Petrenko    | 380501112233 |
| 2          | Maria Shevchenko | 380671234567 |

Оновлена таблиця замовлень:

### Orders (2НФ)

| OrderID | CustomerID |
|---------|------------|
| 101     | 1          |
| 102     | 2          |

### OrderProducts (2НФ)

| OrderID | ProductName |
|---------|-------------|
| 101     | Jacket      |
| 101     | T-Shirt     |
| 101     | Sneakers    |
| 102     | Dress       |
| 102     | Hoodie      |


## 5. Приведення до 3НФ

Створюємо словник товарів (одяг):

### Products

| ProductID | ProductName |
|-----------|-------------|
| 1         | Jacket      |
| 2         | T-Shirt     |
| 3         | Sneakers    |
| 4         | Dress       |
| 5         | Hoodie      |

Таблиця зв’язку:

### OrderProducts (3НФ)

| OrderID | ProductID | Quantity |
|---------|-----------|----------|
| 101     | 1         | 1        |
| 101     | 2         | 1        |
| 101     | 3         | 1        |
| 102     | 4         | 1        |
| 102     | 5         | 1        |


## Підсумкова структура (3НФ)

### Customers
- CustomerID (PK)  
- CustomerName  
- CustomerPhone  

### Orders
- OrderID (PK)  
- CustomerID (FK → Customers.CustomerID)

### Products
- ProductID (PK)  
- ProductName  

### OrderProducts
- OrderID (FK → Orders)  
- ProductID (FK → Products)  
- Quantity  
PRIMARY KEY (OrderID, ProductID)
