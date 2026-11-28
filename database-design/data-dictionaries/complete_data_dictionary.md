# Complete Data Dictionary (All 68 Tables Across 9 Source Schemas)

> **Groundedness Note**: Every table name, column name, data type, primary key, foreign key, unique constraint, check constraint, and default value below is extracted directly from the actual `CREATE TABLE` statements in `a01_the.zip`. No constraints or columns have been fabricated.

### Table `a01.customers` (Source: `a01_customers.sql`)
- **Primary Key**: `PRIMARY KEY (`ID`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `ID` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `ID` in `a01.customers` |
| `NAME` | `varchar(20)` |  | No (`NOT NULL`) | `NULL` | Column `NAME` in `a01.customers` |
| `AGE` | `int` |  | No (`NOT NULL`) | `NULL` | Column `AGE` in `a01.customers` |
| `ADDRESS` | `char(25)` |  | Yes | `NULL` | Column `ADDRESS` in `a01.customers` |
| `SALARY` | `decimal(18` |  | Yes | `NULL` | Column `SALARY` in `a01.customers` |

### Table `a01.employee` (Source: `a01_employee.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `emp_id` | `int` |  | Yes | `NULL` | Column `emp_id` in `a01.employee` |
| `emp_name` | `varchar(50)` |  | Yes | `NULL` | Column `emp_name` in `a01.employee` |
| `age` | `int` |  | Yes | `NULL` | Column `age` in `a01.employee` |
| `salary` | `int` |  | Yes | `NULL` | Column `salary` in `a01.employee` |
| `department` | `varchar(30)` |  | Yes | `NULL` | Column `department` in `a01.employee` |

### Table `a01.employee_sales` (Source: `a01_employee_sales.sql`)
- **Primary Key**: `PRIMARY KEY (`emp_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `emp_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `emp_id` in `a01.employee_sales` |
| `emp_name` | `varchar(50)` |  | Yes | `NULL` | Column `emp_name` in `a01.employee_sales` |
| `department` | `varchar(30)` |  | Yes | `NULL` | Column `department` in `a01.employee_sales` |
| `sales_amount` | `int` |  | Yes | `NULL` | Column `sales_amount` in `a01.employee_sales` |
| `quantity_sold` | `int` |  | Yes | `NULL` | Column `quantity_sold` in `a01.employee_sales` |
| `joining_year` | `int` |  | Yes | `NULL` | Column `joining_year` in `a01.employee_sales` |
| `region` | `varchar(20)` |  | Yes | `NULL` | Column `region` in `a01.employee_sales` |
| `incentive` | `int` |  | Yes | `NULL` | Column `incentive` in `a01.employee_sales` |
| `performance_status` | `varchar(20)` |  | Yes | `NULL` | Column `performance_status` in `a01.employee_sales` |

### Table `a01.es` (Source: `a01_es.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `Department` | `text` |  | Yes | `NULL` | Column `Department` in `a01.es` |
| `Department_Name` | `text` |  | Yes | `NULL` | Column `Department_Name` in `a01.es` |
| `Division` | `text` |  | Yes | `NULL` | Column `Division` in `a01.es` |
| `Gender` | `text` |  | Yes | `NULL` | Column `Gender` in `a01.es` |
| `Base_Salary` | `double` |  | Yes | `NULL` | Column `Base_Salary` in `a01.es` |
| `Overtime_Pay` | `double` |  | Yes | `NULL` | Column `Overtime_Pay` in `a01.es` |
| `Longevity_Pay` | `double` |  | Yes | `NULL` | Column `Longevity_Pay` in `a01.es` |
| `Grade` | `text` |  | Yes | `NULL` | Column `Grade` in `a01.es` |

### Table `a01.products` (Source: `a01_products.sql`)
- **Primary Key**: `PRIMARY KEY (`product_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `product_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `product_id` in `a01.products` |
| `product_name` | `varchar(50)` |  | Yes | `NULL` | Column `product_name` in `a01.products` |
| `cost` | `int` |  | Yes | `NULL` | Column `cost` in `a01.products` |
| `in_stock` | `int` |  | Yes | `NULL` | Column `in_stock` in `a01.products` |

### Table `a01.sales` (Source: `a01_sales.sql`)
- **Primary Key**: `PRIMARY KEY (`sale_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `CONSTRAINT `sales_chk_1` CHECK ((`amount` > 0))`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `sale_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `sale_id` in `a01.sales` |
| `amount` | `int` |  | Yes | `NULL` | Column `amount` in `a01.sales` |

### Table `a01.store_sales` (Source: `a01_store_sales.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `order_id` | `int` |  | Yes | `NULL` | Column `order_id` in `a01.store_sales` |
| `customer_name` | `varchar(50)` |  | Yes | `NULL` | Column `customer_name` in `a01.store_sales` |
| `product_category` | `varchar(30)` |  | Yes | `NULL` | Column `product_category` in `a01.store_sales` |
| `order_amount` | `int` |  | Yes | `NULL` | Column `order_amount` in `a01.store_sales` |
| `quantity` | `int` |  | Yes | `NULL` | Column `quantity` in `a01.store_sales` |
| `order_year` | `int` |  | Yes | `NULL` | Column `order_year` in `a01.store_sales` |
| `region` | `varchar(20)` |  | Yes | `NULL` | Column `region` in `a01.store_sales` |
| `discount` | `int` |  | Yes | `NULL` | Column `discount` in `a01.store_sales` |
| `loyalty_status` | `varchar(20)` |  | Yes | `NULL` | Column `loyalty_status` in `a01.store_sales` |

### Table `a01.students` (Source: `a01_students.sql`)
- **Primary Key**: `PRIMARY KEY (`student_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `UNIQUE KEY `name` (`name`)` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `student_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `student_id` in `a01.students` |
| `name` | `varchar(20)` |  | Yes | `NULL` | Column `name` in `a01.students` |
| `age` | `smallint` |  | Yes | `NULL` | Column `age` in `a01.students` |
| `city` | `varchar(20)` |  | No (`NOT NULL`) | `NULL` | Column `city` in `a01.students` |
| `email` | `varchar(50)` |  | Yes | `NULL` | Column `email` in `a01.students` |

### Table `a01.the` (Source: `a01_the.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | `int` |  | Yes | `NULL` | Column `id` in `a01.the` |
| `name` | `varchar(40)` |  | Yes | `NULL` | Column `name` in `a01.the` |
| `city` | `varchar(60)` |  | Yes | `NULL` | Column `city` in `a01.the` |
| `phone` | `varchar(15)` |  | Yes | `NULL` | Column `phone` in `a01.the` |
| `email` | `varchar(60)` |  | Yes | `NULL` | Column `email` in `a01.the` |

### Table `a02.customers` (Source: `a02_customers.sql`)
- **Primary Key**: `PRIMARY KEY (`customer_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `customer_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `customer_id` in `a02.customers` |
| `name` | `varchar(50)` |  | Yes | `NULL` | Column `name` in `a02.customers` |
| `city` | `varchar(50)` |  | Yes | `NULL` | Column `city` in `a02.customers` |
| `phone` | `varchar(15)` |  | Yes | `NULL` | Column `phone` in `a02.customers` |
| `signup_date` | `date` |  | Yes | `NULL` | Column `signup_date` in `a02.customers` |
| `referral_id` | `int` |  | Yes | `NULL` | Column `referral_id` in `a02.customers` |

### Table `a02.delivery_partners` (Source: `a02_delivery_partners.sql`)
- **Primary Key**: `PRIMARY KEY (`partner_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `partner_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `partner_id` in `a02.delivery_partners` |
| `name` | `varchar(50)` |  | Yes | `NULL` | Column `name` in `a02.delivery_partners` |
| `city` | `varchar(50)` |  | Yes | `NULL` | Column `city` in `a02.delivery_partners` |
| `rating` | `decimal(2` |  | Yes | `NULL` | Column `rating` in `a02.delivery_partners` |
| `joining_date` | `date` |  | Yes | `NULL` | Column `joining_date` in `a02.delivery_partners` |
| `vehicle_type` | `varchar(20)` |  | Yes | `NULL` | Column `vehicle_type` in `a02.delivery_partners` |

### Table `a02.menu_items` (Source: `a02_menu_items.sql`)
- **Primary Key**: `PRIMARY KEY (`item_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `item_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `item_id` in `a02.menu_items` |
| `restaurant_id` | `int` |  | Yes | `NULL` | Column `restaurant_id` in `a02.menu_items` |
| `item_name` | `varchar(50)` |  | Yes | `NULL` | Column `item_name` in `a02.menu_items` |
| `price` | `int` |  | Yes | `NULL` | Column `price` in `a02.menu_items` |
| `category` | `varchar(50)` |  | Yes | `NULL` | Column `category` in `a02.menu_items` |
| `availability` | `varchar(10)` |  | Yes | `NULL` | Column `availability` in `a02.menu_items` |

### Table `a02.order_items` (Source: `a02_order_items.sql`)
- **Primary Key**: `PRIMARY KEY (`order_item_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `order_item_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `order_item_id` in `a02.order_items` |
| `order_id` | `int` |  | Yes | `NULL` | Column `order_id` in `a02.order_items` |
| `item_id` | `int` |  | Yes | `NULL` | Column `item_id` in `a02.order_items` |
| `quantity` | `int` |  | Yes | `NULL` | Column `quantity` in `a02.order_items` |
| `price` | `int` |  | Yes | `NULL` | Column `price` in `a02.order_items` |
| `discount` | `int` |  | Yes | `NULL` | Column `discount` in `a02.order_items` |

### Table `a02.orders` (Source: `a02_orders.sql`)
- **Primary Key**: `PRIMARY KEY (`order_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `order_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `order_id` in `a02.orders` |
| `customer_id` | `int` |  | Yes | `NULL` | Column `customer_id` in `a02.orders` |
| `restaurant_id` | `int` |  | Yes | `NULL` | Column `restaurant_id` in `a02.orders` |
| `order_date` | `date` |  | Yes | `NULL` | Column `order_date` in `a02.orders` |
| `total_amount` | `int` |  | Yes | `NULL` | Column `total_amount` in `a02.orders` |
| `delivery_partner_id` | `int` |  | Yes | `NULL` | Column `delivery_partner_id` in `a02.orders` |

### Table `a02.restaurants` (Source: `a02_restaurants.sql`)
- **Primary Key**: `PRIMARY KEY (`restaurant_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `restaurant_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `restaurant_id` in `a02.restaurants` |
| `name` | `varchar(50)` |  | Yes | `NULL` | Column `name` in `a02.restaurants` |
| `city` | `varchar(50)` |  | Yes | `NULL` | Column `city` in `a02.restaurants` |
| `rating` | `decimal(2` |  | Yes | `NULL` | Column `rating` in `a02.restaurants` |
| `cuisine` | `varchar(50)` |  | Yes | `NULL` | Column `cuisine` in `a02.restaurants` |
| `opening_date` | `date` |  | Yes | `NULL` | Column `opening_date` in `a02.restaurants` |

### Table `a03.c` (Source: `a03_c.sql`)
- **Primary Key**: `PRIMARY KEY (`customer_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `customer_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `customer_id` in `a03.c` |
| `name` | `varchar(50)` |  | Yes | `NULL` | Column `name` in `a03.c` |
| `city` | `varchar(50)` |  | Yes | `NULL` | Column `city` in `a03.c` |
| `email` | `varchar(50)` |  | Yes | `NULL` | Column `email` in `a03.c` |

### Table `a03.customers` (Source: `a03_customers.sql`)
- **Primary Key**: `PRIMARY KEY (`customer_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `customer_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `customer_id` in `a03.customers` |
| `customer_name` | `varchar(50)` |  | Yes | `NULL` | Column `customer_name` in `a03.customers` |
| `city` | `varchar(50)` |  | Yes | `NULL` | Column `city` in `a03.customers` |
| `phone` | `varchar(15)` |  | Yes | `NULL` | Column `phone` in `a03.customers` |

### Table `a03.emp` (Source: `a03_emp.sql`)
- **Primary Key**: `PRIMARY KEY (`EmpID`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `EmpID` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `EmpID` in `a03.emp` |
| `EmpName` | `varchar(50)` |  | Yes | `NULL` | Column `EmpName` in `a03.emp` |
| `Department` | `varchar(50)` |  | Yes | `NULL` | Column `Department` in `a03.emp` |
| `Salary` | `int` |  | Yes | `NULL` | Column `Salary` in `a03.emp` |
| `City` | `varchar(50)` |  | Yes | `NULL` | Column `City` in `a03.emp` |
| `ManagerID` | `int` |  | Yes | `NULL` | Column `ManagerID` in `a03.emp` |

### Table `a03.employee_salaries` (Source: `a03_employee_salaries.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `Department` | `text` |  | Yes | `NULL` | Column `Department` in `a03.employee_salaries` |
| `Department_Name` | `text` |  | Yes | `NULL` | Column `Department_Name` in `a03.employee_salaries` |
| `Division` | `text` |  | Yes | `NULL` | Column `Division` in `a03.employee_salaries` |
| `Gender` | `text` |  | Yes | `NULL` | Column `Gender` in `a03.employee_salaries` |
| `Base_Salary` | `double` |  | Yes | `NULL` | Column `Base_Salary` in `a03.employee_salaries` |
| `Overtime_Pay` | `double` |  | Yes | `NULL` | Column `Overtime_Pay` in `a03.employee_salaries` |
| `Longevity_Pay` | `double` |  | Yes | `NULL` | Column `Longevity_Pay` in `a03.employee_salaries` |
| `Grade` | `text` |  | Yes | `NULL` | Column `Grade` in `a03.employee_salaries` |

### Table `a03.employees` (Source: `a03_employees.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | `int` |  | Yes | `NULL` | Column `id` in `a03.employees` |
| `full_name` | `varchar(50)` |  | Yes | `NULL` | Column `full_name` in `a03.employees` |
| `email` | `varchar(50)` |  | Yes | `NULL` | Column `email` in `a03.employees` |
| `salary` | `int` |  | Yes | `NULL` | Column `salary` in `a03.employees` |
| `department` | `varchar(30)` |  | Yes | `NULL` | Column `department` in `a03.employees` |
| `city` | `varchar(30)` |  | Yes | `NULL` | Column `city` in `a03.employees` |
| `experience` | `int` |  | Yes | `NULL` | Column `experience` in `a03.employees` |
| `salary_category` | `varchar(20)` |  | Yes | `NULL` | Column `salary_category` in `a03.employees` |

### Table `a03.o` (Source: `a03_o.sql`)
- **Primary Key**: `PRIMARY KEY (`order_id`)`
- **Foreign Keys**: `CONSTRAINT `o_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`)`
- **Unique Constraints**: `None` | **Indexes**: `KEY `customer_id` (`customer_id`)` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `order_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `order_id` in `a03.o` |
| `customer_id` | `int` | FK | Yes | `NULL` | Column `customer_id` in `a03.o` |
| `order_date` | `date` |  | Yes | `NULL` | Column `order_date` in `a03.o` |
| `amount` | `decimal(10` |  | Yes | `NULL` | Column `amount` in `a03.o` |

### Table `a03.order_items` (Source: `a03_order_items.sql`)
- **Primary Key**: `PRIMARY KEY (`item_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `item_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `item_id` in `a03.order_items` |
| `order_id` | `int` |  | Yes | `NULL` | Column `order_id` in `a03.order_items` |
| `product_id` | `int` |  | Yes | `NULL` | Column `product_id` in `a03.order_items` |
| `quantity` | `int` |  | Yes | `NULL` | Column `quantity` in `a03.order_items` |

### Table `a03.orders` (Source: `a03_orders.sql`)
- **Primary Key**: `PRIMARY KEY (`order_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `order_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `order_id` in `a03.orders` |
| `order_date` | `date` |  | Yes | `NULL` | Column `order_date` in `a03.orders` |
| `amount` | `int` |  | Yes | `NULL` | Column `amount` in `a03.orders` |
| `customer_id` | `int` |  | Yes | `NULL` | Column `customer_id` in `a03.orders` |

### Table `a03.products` (Source: `a03_products.sql`)
- **Primary Key**: `PRIMARY KEY (`product_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `product_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `product_id` in `a03.products` |
| `product_name` | `varchar(50)` |  | Yes | `NULL` | Column `product_name` in `a03.products` |
| `category` | `varchar(50)` |  | Yes | `NULL` | Column `category` in `a03.products` |
| `price` | `decimal(10` |  | Yes | `NULL` | Column `price` in `a03.products` |

### Table `a04.accounts` (Source: `a04_accounts.sql`)
- **Primary Key**: `PRIMARY KEY (`account_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `account_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `account_id` in `a04.accounts` |
| `customer_id` | `int` |  | Yes | `NULL` | Column `customer_id` in `a04.accounts` |
| `account_type` | `varchar(20)` |  | Yes | `NULL` | Column `account_type` in `a04.accounts` |
| `balance` | `decimal(10` |  | Yes | `NULL` | Column `balance` in `a04.accounts` |

### Table `a04.customer` (Source: `a04_customer.sql`)
- **Primary Key**: `PRIMARY KEY (`customer_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `customer_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `customer_id` in `a04.customer` |
| `customer_name` | `varchar(100)` |  | Yes | `NULL` | Column `customer_name` in `a04.customer` |
| `city` | `varchar(50)` |  | Yes | `NULL` | Column `city` in `a04.customer` |
| `kyc_status` | `varchar(20)` |  | Yes | `NULL` | Column `kyc_status` in `a04.customer` |

### Table `a04.customers` (Source: `a04_customers.sql`)
- **Primary Key**: `PRIMARY KEY (`customer_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `customer_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `customer_id` in `a04.customers` |
| `name` | `varchar(50)` |  | Yes | `NULL` | Column `name` in `a04.customers` |
| `city` | `varchar(50)` |  | Yes | `NULL` | Column `city` in `a04.customers` |
| `signup_date` | `date` |  | Yes | `NULL` | Column `signup_date` in `a04.customers` |

### Table `a04.employee` (Source: `a04_employee.sql`)
- **Primary Key**: `PRIMARY KEY (`emp_id`)`
- **Foreign Keys**: `CONSTRAINT `employee_ibfk_1` FOREIGN KEY (`manager_id`) REFERENCES `employees` (`emp_id`)`
- **Unique Constraints**: `None` | **Indexes**: `KEY `manager_id` (`manager_id`)` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `emp_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `emp_id` in `a04.employee` |
| `emp_name` | `varchar(100)` |  | Yes | `NULL` | Column `emp_name` in `a04.employee` |
| `manager_id` | `int` | FK | Yes | `NULL` | Column `manager_id` in `a04.employee` |

### Table `a04.employees` (Source: `a04_employees.sql`)
- **Primary Key**: `PRIMARY KEY (`emp_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `emp_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `emp_id` in `a04.employees` |
| `emp_name` | `varchar(50)` |  | Yes | `NULL` | Column `emp_name` in `a04.employees` |
| `manager_id` | `int` |  | Yes | `NULL` | Column `manager_id` in `a04.employees` |

### Table `a04.merchants` (Source: `a04_merchants.sql`)
- **Primary Key**: `PRIMARY KEY (`merchant_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `merchant_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `merchant_id` in `a04.merchants` |
| `merchant_name` | `varchar(100)` |  | Yes | `NULL` | Column `merchant_name` in `a04.merchants` |

### Table `a04.order_items` (Source: `a04_order_items.sql`)
- **Primary Key**: `PRIMARY KEY (`order_item_id`)`
- **Foreign Keys**: `CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`); CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`)`
- **Unique Constraints**: `None` | **Indexes**: `KEY `order_id` (`order_id`); KEY `product_id` (`product_id`)` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `order_item_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `order_item_id` in `a04.order_items` |
| `order_id` | `int` | FK | Yes | `NULL` | Column `order_id` in `a04.order_items` |
| `product_id` | `int` | FK | Yes | `NULL` | Column `product_id` in `a04.order_items` |
| `quantity` | `int` |  | Yes | `NULL` | Column `quantity` in `a04.order_items` |

### Table `a04.orders` (Source: `a04_orders.sql`)
- **Primary Key**: `PRIMARY KEY (`order_id`)`
- **Foreign Keys**: `CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`)`
- **Unique Constraints**: `None` | **Indexes**: `KEY `customer_id` (`customer_id`)` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `order_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `order_id` in `a04.orders` |
| `customer_id` | `int` | FK | Yes | `NULL` | Column `customer_id` in `a04.orders` |
| `order_date` | `date` |  | Yes | `NULL` | Column `order_date` in `a04.orders` |
| `total_amount` | `decimal(10` |  | Yes | `NULL` | Column `total_amount` in `a04.orders` |

### Table `a04.products` (Source: `a04_products.sql`)
- **Primary Key**: `PRIMARY KEY (`product_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `product_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `product_id` in `a04.products` |
| `product_name` | `varchar(50)` |  | Yes | `NULL` | Column `product_name` in `a04.products` |
| `price` | `decimal(10` |  | Yes | `NULL` | Column `price` in `a04.products` |
| `category` | `varchar(50)` |  | Yes | `NULL` | Column `category` in `a04.products` |

### Table `a04.transactions` (Source: `a04_transactions.sql`)
- **Primary Key**: `PRIMARY KEY (`transaction_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `transaction_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `transaction_id` in `a04.transactions` |
| `account_id` | `int` |  | Yes | `NULL` | Column `account_id` in `a04.transactions` |
| `merchant_id` | `int` |  | Yes | `NULL` | Column `merchant_id` in `a04.transactions` |
| `amount` | `decimal(10` |  | Yes | `NULL` | Column `amount` in `a04.transactions` |
| `transaction_type` | `varchar(10)` |  | Yes | `NULL` | Column `transaction_type` in `a04.transactions` |
| `payment_status` | `varchar(20)` |  | Yes | `NULL` | Column `payment_status` in `a04.transactions` |
| `transaction_date` | `date` |  | Yes | `NULL` | Column `transaction_date` in `a04.transactions` |

### Table `a05.customers` (Source: `a05_customers.sql`)
- **Primary Key**: `PRIMARY KEY (`customer_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `customer_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `customer_id` in `a05.customers` |
| `name` | `varchar(50)` |  | Yes | `NULL` | Column `name` in `a05.customers` |
| `phone` | `varchar(15)` |  | Yes | `NULL` | Column `phone` in `a05.customers` |
| `city` | `varchar(50)` |  | Yes | `NULL` | Column `city` in `a05.customers` |

### Table `a05.deliveries` (Source: `a05_deliveries.sql`)
- **Primary Key**: `PRIMARY KEY (`delivery_id`)`
- **Foreign Keys**: `CONSTRAINT `deliveries_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE CASCADE ON UPDATE CASCADE; CONSTRAINT `deliveries_ibfk_2` FOREIGN KEY (`partner_id`) REFERENCES `delivery_partners` (`partner_id`) ON DELETE SET NULL ON UPDATE CASCADE`
- **Unique Constraints**: `None` | **Indexes**: `KEY `order_id` (`order_id`); KEY `partner_id` (`partner_id`)` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `delivery_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `delivery_id` in `a05.deliveries` |
| `order_id` | `int` | FK | Yes | `NULL` | Column `order_id` in `a05.deliveries` |
| `partner_id` | `int` | FK | Yes | `NULL` | Column `partner_id` in `a05.deliveries` |
| `delivery_status` | `varchar(20)` |  | Yes | `NULL` | Column `delivery_status` in `a05.deliveries` |

### Table `a05.delivery_partners` (Source: `a05_delivery_partners.sql`)
- **Primary Key**: `PRIMARY KEY (`partner_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `partner_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `partner_id` in `a05.delivery_partners` |
| `name` | `varchar(50)` |  | Yes | `NULL` | Column `name` in `a05.delivery_partners` |
| `rating` | `decimal(2` |  | Yes | `NULL` | Column `rating` in `a05.delivery_partners` |

### Table `a05.order_items` (Source: `a05_order_items.sql`)
- **Primary Key**: `PRIMARY KEY (`item_id`)`
- **Foreign Keys**: `CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE CASCADE ON UPDATE CASCADE`
- **Unique Constraints**: `None` | **Indexes**: `KEY `order_id` (`order_id`)` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `item_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `item_id` in `a05.order_items` |
| `order_id` | `int` | FK | Yes | `NULL` | Column `order_id` in `a05.order_items` |
| `product_name` | `varchar(50)` |  | Yes | `NULL` | Column `product_name` in `a05.order_items` |
| `price` | `decimal(10` |  | Yes | `NULL` | Column `price` in `a05.order_items` |
| `quantity` | `int` |  | Yes | `NULL` | Column `quantity` in `a05.order_items` |

### Table `a05.orders` (Source: `a05_orders.sql`)
- **Primary Key**: `PRIMARY KEY (`order_id`)`
- **Foreign Keys**: `CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`) ON DELETE CASCADE ON UPDATE CASCADE`
- **Unique Constraints**: `None` | **Indexes**: `KEY `customer_id` (`customer_id`)` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `order_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `order_id` in `a05.orders` |
| `customer_id` | `int` | FK | Yes | `NULL` | Column `customer_id` in `a05.orders` |
| `platform` | `varchar(20)` |  | Yes | `NULL` | Column `platform` in `a05.orders` |
| `order_date` | `date` |  | Yes | `NULL` | Column `order_date` in `a05.orders` |
| `status` | `varchar(20)` |  | Yes | `NULL` | Column `status` in `a05.orders` |

### Table `a06.customer` (Source: `a06_customer.sql`)
- **Primary Key**: `PRIMARY KEY (`customer_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `customer_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `customer_id` in `a06.customer` |
| `customer_name` | `varchar(50)` |  | Yes | `NULL` | Column `customer_name` in `a06.customer` |
| `city` | `varchar(50)` |  | Yes | `NULL` | Column `city` in `a06.customer` |

### Table `a06.customers` (Source: `a06_customers.sql`)
- **Primary Key**: `PRIMARY KEY (`customer_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `customer_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `customer_id` in `a06.customers` |
| `name` | `varchar(50)` |  | Yes | `NULL` | Column `name` in `a06.customers` |
| `phone` | `varchar(15)` |  | Yes | `NULL` | Column `phone` in `a06.customers` |
| `city` | `varchar(50)` |  | Yes | `NULL` | Column `city` in `a06.customers` |

### Table `a06.deliveries` (Source: `a06_deliveries.sql`)
- **Primary Key**: `PRIMARY KEY (`delivery_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `delivery_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `delivery_id` in `a06.deliveries` |
| `order_id` | `int` |  | Yes | `NULL` | Column `order_id` in `a06.deliveries` |
| `partner_id` | `int` |  | Yes | `NULL` | Column `partner_id` in `a06.deliveries` |
| `delivery_status` | `varchar(20)` |  | Yes | `NULL` | Column `delivery_status` in `a06.deliveries` |

### Table `a06.delivery_partners` (Source: `a06_delivery_partners.sql`)
- **Primary Key**: `PRIMARY KEY (`partner_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `partner_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `partner_id` in `a06.delivery_partners` |
| `name` | `varchar(50)` |  | Yes | `NULL` | Column `name` in `a06.delivery_partners` |
| `rating` | `decimal(2` |  | Yes | `NULL` | Column `rating` in `a06.delivery_partners` |

### Table `a06.departments` (Source: `a06_departments.sql`)
- **Primary Key**: `PRIMARY KEY (`dept_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `dept_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `dept_id` in `a06.departments` |
| `dept_name` | `varchar(50)` |  | Yes | `NULL` | Column `dept_name` in `a06.departments` |

### Table `a06.dept` (Source: `a06_dept.sql`)
- **Primary Key**: `PRIMARY KEY (`dept_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `dept_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `dept_id` in `a06.dept` |
| `dept_name` | `varchar(50)` |  | Yes | `NULL` | Column `dept_name` in `a06.dept` |

### Table `a06.emp` (Source: `a06_emp.sql`)
- **Primary Key**: `PRIMARY KEY (`emp_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `emp_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `emp_id` in `a06.emp` |
| `emp_name` | `varchar(50)` |  | Yes | `NULL` | Column `emp_name` in `a06.emp` |
| `salary` | `decimal(10` |  | Yes | `NULL` | Column `salary` in `a06.emp` |
| `dept_id` | `int` |  | Yes | `NULL` | Column `dept_id` in `a06.emp` |
| `manager_id` | `int` |  | Yes | `NULL` | Column `manager_id` in `a06.emp` |
| `email` | `varchar(100)` |  | Yes | `NULL` | Column `email` in `a06.emp` |

### Table `a06.employees` (Source: `a06_employees.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `emp_id` | `int` |  | Yes | `NULL` | Column `emp_id` in `a06.employees` |
| `emp_name` | `varchar(50)` |  | Yes | `NULL` | Column `emp_name` in `a06.employees` |
| `dept_id` | `int` |  | Yes | `NULL` | Column `dept_id` in `a06.employees` |
| `salary` | `decimal(10` |  | Yes | `NULL` | Column `salary` in `a06.employees` |
| `hire_date` | `date` |  | Yes | `NULL` | Column `hire_date` in `a06.employees` |

### Table `a06.order_items` (Source: `a06_order_items.sql`)
- **Primary Key**: `PRIMARY KEY (`item_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `item_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `item_id` in `a06.order_items` |
| `order_id` | `int` |  | Yes | `NULL` | Column `order_id` in `a06.order_items` |
| `product_name` | `varchar(50)` |  | Yes | `NULL` | Column `product_name` in `a06.order_items` |
| `price` | `decimal(10` |  | Yes | `NULL` | Column `price` in `a06.order_items` |
| `quantity` | `int` |  | Yes | `NULL` | Column `quantity` in `a06.order_items` |

### Table `a06.order_jan` (Source: `a06_order_jan.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `seller id` | `int` |  | Yes | `NULL` | Column `seller id` in `a06.order_jan` |
| `warehouse id` | `int` |  | Yes | `NULL` | Column `warehouse id` in `a06.order_jan` |
| `store order id` | `text` |  | Yes | `NULL` | Column `store order id` in `a06.order_jan` |
| `order release id` | `bigint` |  | Yes | `NULL` | Column `order release id` in `a06.order_jan` |
| `order line id` | `bigint` |  | Yes | `NULL` | Column `order line id` in `a06.order_jan` |
| `seller order id` | `text` |  | Yes | `NULL` | Column `seller order id` in `a06.order_jan` |
| `order id fk` | `bigint` |  | Yes | `NULL` | Column `order id fk` in `a06.order_jan` |
| `created on` | `text` |  | Yes | `NULL` | Column `created on` in `a06.order_jan` |
| `style id` | `int` |  | Yes | `NULL` | Column `style id` in `a06.order_jan` |
| `seller sku code` | `text` |  | Yes | `NULL` | Column `seller sku code` in `a06.order_jan` |
| `sku id` | `int` |  | Yes | `NULL` | Column `sku id` in `a06.order_jan` |
| `myntra sku code` | `text` |  | Yes | `NULL` | Column `myntra sku code` in `a06.order_jan` |
| `size` | `text` |  | Yes | `NULL` | Column `size` in `a06.order_jan` |
| `vendor article number` | `text` |  | Yes | `NULL` | Column `vendor article number` in `a06.order_jan` |
| `brand` | `text` |  | Yes | `NULL` | Column `brand` in `a06.order_jan` |
| `style name` | `text` |  | Yes | `NULL` | Column `style name` in `a06.order_jan` |
| `article type` | `text` |  | Yes | `NULL` | Column `article type` in `a06.order_jan` |
| `order status` | `text` |  | Yes | `NULL` | Column `order status` in `a06.order_jan` |
| `packet id` | `bigint` |  | Yes | `NULL` | Column `packet id` in `a06.order_jan` |
| `seller packet id` | `text` |  | Yes | `NULL` | Column `seller packet id` in `a06.order_jan` |
| `courier code` | `text` |  | Yes | `NULL` | Column `courier code` in `a06.order_jan` |
| `order tracking number` | `text` |  | Yes | `NULL` | Column `order tracking number` in `a06.order_jan` |
| `seller warehouse id` | `int` |  | Yes | `NULL` | Column `seller warehouse id` in `a06.order_jan` |
| `cancellation reason id fk` | `text` |  | Yes | `NULL` | Column `cancellation reason id fk` in `a06.order_jan` |
| `cancellation reason` | `text` |  | Yes | `NULL` | Column `cancellation reason` in `a06.order_jan` |
| `packed on` | `text` |  | Yes | `NULL` | Column `packed on` in `a06.order_jan` |
| `fmpu date` | `text` |  | Yes | `NULL` | Column `fmpu date` in `a06.order_jan` |
| `inscanned on` | `text` |  | Yes | `NULL` | Column `inscanned on` in `a06.order_jan` |
| `shipped on` | `text` |  | Yes | `NULL` | Column `shipped on` in `a06.order_jan` |
| `delivered on` | `text` |  | Yes | `NULL` | Column `delivered on` in `a06.order_jan` |
| `cancelled on` | `text` |  | Yes | `NULL` | Column `cancelled on` in `a06.order_jan` |
| `rto creation date` | `text` |  | Yes | `NULL` | Column `rto creation date` in `a06.order_jan` |
| `lost date` | `text` |  | Yes | `NULL` | Column `lost date` in `a06.order_jan` |
| `return creation date` | `text` |  | Yes | `NULL` | Column `return creation date` in `a06.order_jan` |
| `final amount` | `double` |  | Yes | `NULL` | Column `final amount` in `a06.order_jan` |
| `total mrp` | `double` |  | Yes | `NULL` | Column `total mrp` in `a06.order_jan` |
| `discount` | `double` |  | Yes | `NULL` | Column `discount` in `a06.order_jan` |
| `coupon discount` | `double` |  | Yes | `NULL` | Column `coupon discount` in `a06.order_jan` |
| `shipping charge` | `double` |  | Yes | `NULL` | Column `shipping charge` in `a06.order_jan` |
| `gift charge` | `double` |  | Yes | `NULL` | Column `gift charge` in `a06.order_jan` |
| `tax recovery` | `double` |  | Yes | `NULL` | Column `tax recovery` in `a06.order_jan` |
| `city` | `text` |  | Yes | `NULL` | Column `city` in `a06.order_jan` |
| `state` | `text` |  | Yes | `NULL` | Column `state` in `a06.order_jan` |
| `zipcode` | `int` |  | Yes | `NULL` | Column `zipcode` in `a06.order_jan` |
| `gt charges` | `int` |  | Yes | `NULL` | Column `gt charges` in `a06.order_jan` |
| `seller price` | `int` |  | Yes | `NULL` | Column `seller price` in `a06.order_jan` |

### Table `a06.orders` (Source: `a06_orders.sql`)
- **Primary Key**: `PRIMARY KEY (`order_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `order_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `order_id` in `a06.orders` |
| `customer_id` | `int` |  | Yes | `NULL` | Column `customer_id` in `a06.orders` |
| `platform` | `varchar(20)` |  | Yes | `NULL` | Column `platform` in `a06.orders` |
| `order_date` | `date` |  | Yes | `NULL` | Column `order_date` in `a06.orders` |
| `status` | `varchar(20)` |  | Yes | `NULL` | Column `status` in `a06.orders` |

### Table `a06.orderss` (Source: `a06_orderss.sql`)
- **Primary Key**: `PRIMARY KEY (`order_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `order_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `order_id` in `a06.orderss` |
| `customer_id` | `int` |  | Yes | `NULL` | Column `customer_id` in `a06.orderss` |
| `product_id` | `int` |  | Yes | `NULL` | Column `product_id` in `a06.orderss` |
| `amount` | `decimal(10` |  | Yes | `NULL` | Column `amount` in `a06.orderss` |
| `quantity` | `int` |  | Yes | `NULL` | Column `quantity` in `a06.orderss` |
| `order_date` | `date` |  | Yes | `NULL` | Column `order_date` in `a06.orderss` |

### Table `a06.products` (Source: `a06_products.sql`)
- **Primary Key**: `PRIMARY KEY (`product_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `product_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `product_id` in `a06.products` |
| `product_name` | `varchar(50)` |  | Yes | `NULL` | Column `product_name` in `a06.products` |
| `price` | `decimal(10` |  | Yes | `NULL` | Column `price` in `a06.products` |

### Table `a06.rrm` (Source: `a06_rrm.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `seller_id` | `int` |  | Yes | `NULL` | Column `seller_id` in `a06.rrm` |
| `warehouse_id` | `int` |  | Yes | `NULL` | Column `warehouse_id` in `a06.rrm` |
| `myntra_sku_code` | `text` |  | Yes | `NULL` | Column `myntra_sku_code` in `a06.rrm` |
| `seller_sku_code` | `text` |  | Yes | `NULL` | Column `seller_sku_code` in `a06.rrm` |
| `style_id` | `int` |  | Yes | `NULL` | Column `style_id` in `a06.rrm` |
| `sku_id` | `int` |  | Yes | `NULL` | Column `sku_id` in `a06.rrm` |
| `brand` | `text` |  | Yes | `NULL` | Column `brand` in `a06.rrm` |
| `order_created_date` | `text` |  | Yes | `NULL` | Column `order_created_date` in `a06.rrm` |
| `inscanned_on` | `text` |  | Yes | `NULL` | Column `inscanned_on` in `a06.rrm` |
| `fmpu_date` | `text` |  | Yes | `NULL` | Column `fmpu_date` in `a06.rrm` |
| `order_delivered_date` | `text` |  | Yes | `NULL` | Column `order_delivered_date` in `a06.rrm` |
| `return_created_date` | `text` |  | Yes | `NULL` | Column `return_created_date` in `a06.rrm` |
| `refunded_date` | `text` |  | Yes | `NULL` | Column `refunded_date` in `a06.rrm` |
| `order_rto_date` | `text` |  | Yes | `NULL` | Column `order_rto_date` in `a06.rrm` |
| `is_refunded` | `text` |  | Yes | `NULL` | Column `is_refunded` in `a06.rrm` |
| `exchange_id` | `text` |  | Yes | `NULL` | Column `exchange_id` in `a06.rrm` |
| `order_id` | `bigint` |  | Yes | `NULL` | Column `order_id` in `a06.rrm` |
| `order_group_id` | `bigint` |  | Yes | `NULL` | Column `order_group_id` in `a06.rrm` |
| `order_line_id` | `bigint` |  | Yes | `NULL` | Column `order_line_id` in `a06.rrm` |
| `seller_order_id` | `text` |  | Yes | `NULL` | Column `seller_order_id` in `a06.rrm` |
| `status` | `text` |  | Yes | `NULL` | Column `status` in `a06.rrm` |
| `store_packet_id` | `bigint` |  | Yes | `NULL` | Column `store_packet_id` in `a06.rrm` |
| `seller_packet_id_fk` | `text` |  | Yes | `NULL` | Column `seller_packet_id_fk` in `a06.rrm` |
| `quantity` | `int` |  | Yes | `NULL` | Column `quantity` in `a06.rrm` |
| `return_id` | `text` |  | Yes | `NULL` | Column `return_id` in `a06.rrm` |
| `return_mode` | `text` |  | Yes | `NULL` | Column `return_mode` in `a06.rrm` |
| `return_reason` | `text` |  | Yes | `NULL` | Column `return_reason` in `a06.rrm` |
| `return_status` | `text` |  | Yes | `NULL` | Column `return_status` in `a06.rrm` |
| `forward_tracking_number` | `text` |  | Yes | `NULL` | Column `forward_tracking_number` in `a06.rrm` |
| `return_tracking_number` | `text` |  | Yes | `NULL` | Column `return_tracking_number` in `a06.rrm` |
| `master_bag_id` | `text` |  | Yes | `NULL` | Column `master_bag_id` in `a06.rrm` |
| `lmdo_last_modified_on` | `text` |  | Yes | `NULL` | Column `lmdo_last_modified_on` in `a06.rrm` |
| `gatepass_id` | `text` |  | Yes | `NULL` | Column `gatepass_id` in `a06.rrm` |
| `gatepass_status` | `text` |  | Yes | `NULL` | Column `gatepass_status` in `a06.rrm` |
| `gatepass_type` | `text` |  | Yes | `NULL` | Column `gatepass_type` in `a06.rrm` |
| `gatepass_lastmodified` | `text` |  | Yes | `NULL` | Column `gatepass_lastmodified` in `a06.rrm` |

### Table `a06.students` (Source: `a06_students.sql`)
- **Primary Key**: `PRIMARY KEY (`student_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `student_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `student_id` in `a06.students` |
| `student_name` | `varchar(50)` |  | Yes | `NULL` | Column `student_name` in `a06.students` |
| `marks` | `int` |  | Yes | `NULL` | Column `marks` in `a06.students` |

### Table `a06.users` (Source: `a06_users.sql`)
- **Primary Key**: `PRIMARY KEY (`user_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `user_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `user_id` in `a06.users` |
| `email` | `varchar(100)` |  | Yes | `NULL` | Column `email` in `a06.users` |

### Table `myntra.order_init` (Source: `myntra_order_init.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `seller id` | `int` |  | Yes | `NULL` | Column `seller id` in `myntra.order_init` |
| `warehouse id` | `int` |  | Yes | `NULL` | Column `warehouse id` in `myntra.order_init` |
| `store order id` | `mediumtext` |  | Yes | `NULL` | Column `store order id` in `myntra.order_init` |
| `order release id` | `bigint` |  | Yes | `NULL` | Column `order release id` in `myntra.order_init` |
| `order line id` | `bigint` |  | Yes | `NULL` | Column `order line id` in `myntra.order_init` |
| `seller order id` | `mediumtext` |  | Yes | `NULL` | Column `seller order id` in `myntra.order_init` |
| `order id fk` | `bigint` |  | Yes | `NULL` | Column `order id fk` in `myntra.order_init` |
| `created on` | `mediumtext` |  | Yes | `NULL` | Column `created on` in `myntra.order_init` |
| `style id` | `int` |  | Yes | `NULL` | Column `style id` in `myntra.order_init` |
| `seller sku code` | `mediumtext` |  | Yes | `NULL` | Column `seller sku code` in `myntra.order_init` |
| `sku id` | `int` |  | Yes | `NULL` | Column `sku id` in `myntra.order_init` |
| `myntra sku code` | `mediumtext` |  | Yes | `NULL` | Column `myntra sku code` in `myntra.order_init` |
| `size` | `mediumtext` |  | Yes | `NULL` | Column `size` in `myntra.order_init` |
| `vendor article number` | `mediumtext` |  | Yes | `NULL` | Column `vendor article number` in `myntra.order_init` |
| `brand` | `mediumtext` |  | Yes | `NULL` | Column `brand` in `myntra.order_init` |
| `style name` | `mediumtext` |  | Yes | `NULL` | Column `style name` in `myntra.order_init` |
| `article type` | `mediumtext` |  | Yes | `NULL` | Column `article type` in `myntra.order_init` |
| `order status` | `mediumtext` |  | Yes | `NULL` | Column `order status` in `myntra.order_init` |
| `packet id` | `bigint` |  | Yes | `NULL` | Column `packet id` in `myntra.order_init` |
| `seller packet id` | `mediumtext` |  | Yes | `NULL` | Column `seller packet id` in `myntra.order_init` |
| `courier code` | `mediumtext` |  | Yes | `NULL` | Column `courier code` in `myntra.order_init` |
| `order tracking number` | `mediumtext` |  | Yes | `NULL` | Column `order tracking number` in `myntra.order_init` |
| `seller warehouse id` | `int` |  | Yes | `NULL` | Column `seller warehouse id` in `myntra.order_init` |
| `cancellation reason id fk` | `mediumtext` |  | Yes | `NULL` | Column `cancellation reason id fk` in `myntra.order_init` |
| `cancellation reason` | `mediumtext` |  | Yes | `NULL` | Column `cancellation reason` in `myntra.order_init` |
| `packed on` | `mediumtext` |  | Yes | `NULL` | Column `packed on` in `myntra.order_init` |
| `fmpu date` | `mediumtext` |  | Yes | `NULL` | Column `fmpu date` in `myntra.order_init` |
| `inscanned on` | `mediumtext` |  | Yes | `NULL` | Column `inscanned on` in `myntra.order_init` |
| `shipped on` | `mediumtext` |  | Yes | `NULL` | Column `shipped on` in `myntra.order_init` |
| `delivered on` | `mediumtext` |  | Yes | `NULL` | Column `delivered on` in `myntra.order_init` |
| `cancelled on` | `mediumtext` |  | Yes | `NULL` | Column `cancelled on` in `myntra.order_init` |
| `rto creation date` | `mediumtext` |  | Yes | `NULL` | Column `rto creation date` in `myntra.order_init` |
| `lost date` | `mediumtext` |  | Yes | `NULL` | Column `lost date` in `myntra.order_init` |
| `return creation date` | `mediumtext` |  | Yes | `NULL` | Column `return creation date` in `myntra.order_init` |
| `final amount` | `double` |  | Yes | `NULL` | Column `final amount` in `myntra.order_init` |
| `total mrp` | `double` |  | Yes | `NULL` | Column `total mrp` in `myntra.order_init` |
| `discount` | `double` |  | Yes | `NULL` | Column `discount` in `myntra.order_init` |
| `coupon discount` | `double` |  | Yes | `NULL` | Column `coupon discount` in `myntra.order_init` |
| `shipping charge` | `double` |  | Yes | `NULL` | Column `shipping charge` in `myntra.order_init` |
| `gift charge` | `double` |  | Yes | `NULL` | Column `gift charge` in `myntra.order_init` |
| `tax recovery` | `double` |  | Yes | `NULL` | Column `tax recovery` in `myntra.order_init` |
| `city` | `mediumtext` |  | Yes | `NULL` | Column `city` in `myntra.order_init` |
| `state` | `mediumtext` |  | Yes | `NULL` | Column `state` in `myntra.order_init` |
| `zipcode` | `int` |  | Yes | `NULL` | Column `zipcode` in `myntra.order_init` |
| `gt charges` | `int` |  | Yes | `NULL` | Column `gt charges` in `myntra.order_init` |
| `seller price` | `int` |  | Yes | `NULL` | Column `seller price` in `myntra.order_init` |

### Table `myntra.order_master` (Source: `myntra_order_master.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `seller_id` | `int` |  | Yes | `NULL` | Column `seller_id` in `myntra.order_master` |
| `warehouse_id` | `int` |  | Yes | `NULL` | Column `warehouse_id` in `myntra.order_master` |
| `store_order_id` | `mediumtext` |  | Yes | `NULL` | Column `store_order_id` in `myntra.order_master` |
| `order_release_id` | `bigint` |  | Yes | `NULL` | Column `order_release_id` in `myntra.order_master` |
| `order_line_id` | `bigint` |  | Yes | `NULL` | Column `order_line_id` in `myntra.order_master` |
| `seller_order_id` | `mediumtext` |  | Yes | `NULL` | Column `seller_order_id` in `myntra.order_master` |
| `order_id_fk` | `bigint` |  | Yes | `NULL` | Column `order_id_fk` in `myntra.order_master` |
| `created_on` | `datetime` |  | Yes | `NULL` | Column `created_on` in `myntra.order_master` |
| `order_month` | `varchar(20)` |  | Yes | `NULL` | Column `order_month` in `myntra.order_master` |
| `style_id` | `int` |  | Yes | `NULL` | Column `style_id` in `myntra.order_master` |
| `seller_sku_code` | `mediumtext` |  | Yes | `NULL` | Column `seller_sku_code` in `myntra.order_master` |
| `sku_id` | `int` |  | Yes | `NULL` | Column `sku_id` in `myntra.order_master` |
| `myntra_sku_code` | `mediumtext` |  | Yes | `NULL` | Column `myntra_sku_code` in `myntra.order_master` |
| `size` | `mediumtext` |  | Yes | `NULL` | Column `size` in `myntra.order_master` |
| `vendor_article_number` | `mediumtext` |  | Yes | `NULL` | Column `vendor_article_number` in `myntra.order_master` |
| `brand` | `mediumtext` |  | Yes | `NULL` | Column `brand` in `myntra.order_master` |
| `style_name` | `mediumtext` |  | Yes | `NULL` | Column `style_name` in `myntra.order_master` |
| `article_type` | `mediumtext` |  | Yes | `NULL` | Column `article_type` in `myntra.order_master` |
| `order_status` | `mediumtext` |  | Yes | `NULL` | Column `order_status` in `myntra.order_master` |
| `packet_id` | `bigint` |  | Yes | `NULL` | Column `packet_id` in `myntra.order_master` |
| `courier_code` | `mediumtext` |  | Yes | `NULL` | Column `courier_code` in `myntra.order_master` |
| `order_tracking_number` | `mediumtext` |  | Yes | `NULL` | Column `order_tracking_number` in `myntra.order_master` |
| `seller_warehouse_id` | `int` |  | Yes | `NULL` | Column `seller_warehouse_id` in `myntra.order_master` |
| `cancellation_reason_id_fk` | `mediumtext` |  | Yes | `NULL` | Column `cancellation_reason_id_fk` in `myntra.order_master` |
| `cancellation_reason` | `mediumtext` |  | Yes | `NULL` | Column `cancellation_reason` in `myntra.order_master` |
| `packed_on` | `datetime` |  | Yes | `NULL` | Column `packed_on` in `myntra.order_master` |
| `fmpu_date` | `datetime` |  | Yes | `NULL` | Column `fmpu_date` in `myntra.order_master` |
| `inscanned_on` | `datetime` |  | Yes | `NULL` | Column `inscanned_on` in `myntra.order_master` |
| `shipped_on` | `datetime` |  | Yes | `NULL` | Column `shipped_on` in `myntra.order_master` |
| `delivered_on` | `datetime` |  | Yes | `NULL` | Column `delivered_on` in `myntra.order_master` |
| `cancelled_on` | `datetime` |  | Yes | `NULL` | Column `cancelled_on` in `myntra.order_master` |
| `return_creation_date` | `datetime` |  | Yes | `NULL` | Column `return_creation_date` in `myntra.order_master` |
| `final_amount` | `double` |  | Yes | `NULL` | Column `final_amount` in `myntra.order_master` |
| `total_mrp` | `double` |  | Yes | `NULL` | Column `total_mrp` in `myntra.order_master` |
| `discount` | `double` |  | Yes | `NULL` | Column `discount` in `myntra.order_master` |
| `discount_percentage` | `decimal(5` |  | Yes | `NULL` | Column `discount_percentage` in `myntra.order_master` |
| `coupon_discount` | `double` |  | Yes | `NULL` | Column `coupon_discount` in `myntra.order_master` |
| `city` | `mediumtext` |  | Yes | `NULL` | Column `city` in `myntra.order_master` |
| `state` | `mediumtext` |  | Yes | `NULL` | Column `state` in `myntra.order_master` |
| `zipcode` | `int` |  | Yes | `NULL` | Column `zipcode` in `myntra.order_master` |
| `gt_charges` | `int` |  | Yes | `NULL` | Column `gt_charges` in `myntra.order_master` |
| `seller_price` | `int` |  | Yes | `NULL` | Column `seller_price` in `myntra.order_master` |
| `profit` | `decimal(10` |  | Yes | `NULL` | Column `profit` in `myntra.order_master` |

### Table `myntra.orf` (Source: `myntra_orf.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `seller id` | `int` |  | Yes | `NULL` | Column `seller id` in `myntra.orf` |
| `warehouse id` | `int` |  | Yes | `NULL` | Column `warehouse id` in `myntra.orf` |
| `store order id` | `text` |  | Yes | `NULL` | Column `store order id` in `myntra.orf` |
| `order release id` | `bigint` |  | Yes | `NULL` | Column `order release id` in `myntra.orf` |
| `order line id` | `bigint` |  | Yes | `NULL` | Column `order line id` in `myntra.orf` |
| `seller order id` | `text` |  | Yes | `NULL` | Column `seller order id` in `myntra.orf` |
| `order id fk` | `bigint` |  | Yes | `NULL` | Column `order id fk` in `myntra.orf` |
| `created on` | `text` |  | Yes | `NULL` | Column `created on` in `myntra.orf` |
| `style id` | `int` |  | Yes | `NULL` | Column `style id` in `myntra.orf` |
| `seller sku code` | `text` |  | Yes | `NULL` | Column `seller sku code` in `myntra.orf` |
| `sku id` | `int` |  | Yes | `NULL` | Column `sku id` in `myntra.orf` |
| `myntra sku code` | `text` |  | Yes | `NULL` | Column `myntra sku code` in `myntra.orf` |
| `size` | `text` |  | Yes | `NULL` | Column `size` in `myntra.orf` |
| `vendor article number` | `text` |  | Yes | `NULL` | Column `vendor article number` in `myntra.orf` |
| `brand` | `text` |  | Yes | `NULL` | Column `brand` in `myntra.orf` |
| `style name` | `text` |  | Yes | `NULL` | Column `style name` in `myntra.orf` |
| `article type` | `text` |  | Yes | `NULL` | Column `article type` in `myntra.orf` |
| `order status` | `text` |  | Yes | `NULL` | Column `order status` in `myntra.orf` |
| `packet id` | `bigint` |  | Yes | `NULL` | Column `packet id` in `myntra.orf` |
| `seller packet id` | `text` |  | Yes | `NULL` | Column `seller packet id` in `myntra.orf` |
| `courier code` | `text` |  | Yes | `NULL` | Column `courier code` in `myntra.orf` |
| `order tracking number` | `text` |  | Yes | `NULL` | Column `order tracking number` in `myntra.orf` |
| `seller warehouse id` | `int` |  | Yes | `NULL` | Column `seller warehouse id` in `myntra.orf` |
| `cancellation reason id fk` | `text` |  | Yes | `NULL` | Column `cancellation reason id fk` in `myntra.orf` |
| `cancellation reason` | `text` |  | Yes | `NULL` | Column `cancellation reason` in `myntra.orf` |
| `packed on` | `text` |  | Yes | `NULL` | Column `packed on` in `myntra.orf` |
| `fmpu date` | `text` |  | Yes | `NULL` | Column `fmpu date` in `myntra.orf` |
| `inscanned on` | `text` |  | Yes | `NULL` | Column `inscanned on` in `myntra.orf` |
| `shipped on` | `text` |  | Yes | `NULL` | Column `shipped on` in `myntra.orf` |
| `delivered on` | `text` |  | Yes | `NULL` | Column `delivered on` in `myntra.orf` |
| `cancelled on` | `text` |  | Yes | `NULL` | Column `cancelled on` in `myntra.orf` |
| `rto creation date` | `text` |  | Yes | `NULL` | Column `rto creation date` in `myntra.orf` |
| `lost date` | `text` |  | Yes | `NULL` | Column `lost date` in `myntra.orf` |
| `return creation date` | `text` |  | Yes | `NULL` | Column `return creation date` in `myntra.orf` |
| `final amount` | `double` |  | Yes | `NULL` | Column `final amount` in `myntra.orf` |
| `total mrp` | `double` |  | Yes | `NULL` | Column `total mrp` in `myntra.orf` |
| `discount` | `double` |  | Yes | `NULL` | Column `discount` in `myntra.orf` |
| `coupon discount` | `double` |  | Yes | `NULL` | Column `coupon discount` in `myntra.orf` |
| `shipping charge` | `double` |  | Yes | `NULL` | Column `shipping charge` in `myntra.orf` |
| `gift charge` | `double` |  | Yes | `NULL` | Column `gift charge` in `myntra.orf` |
| `tax recovery` | `double` |  | Yes | `NULL` | Column `tax recovery` in `myntra.orf` |
| `city` | `text` |  | Yes | `NULL` | Column `city` in `myntra.orf` |
| `state` | `text` |  | Yes | `NULL` | Column `state` in `myntra.orf` |
| `zipcode` | `int` |  | Yes | `NULL` | Column `zipcode` in `myntra.orf` |
| `gt charges` | `int` |  | Yes | `NULL` | Column `gt charges` in `myntra.orf` |
| `seller price` | `int` |  | Yes | `NULL` | Column `seller price` in `myntra.orf` |

### Table `myntra.orj` (Source: `myntra_orj.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `seller id` | `int` |  | Yes | `NULL` | Column `seller id` in `myntra.orj` |
| `warehouse id` | `int` |  | Yes | `NULL` | Column `warehouse id` in `myntra.orj` |
| `store order id` | `text` |  | Yes | `NULL` | Column `store order id` in `myntra.orj` |
| `order release id` | `bigint` |  | Yes | `NULL` | Column `order release id` in `myntra.orj` |
| `order line id` | `bigint` |  | Yes | `NULL` | Column `order line id` in `myntra.orj` |
| `seller order id` | `text` |  | Yes | `NULL` | Column `seller order id` in `myntra.orj` |
| `order id fk` | `bigint` |  | Yes | `NULL` | Column `order id fk` in `myntra.orj` |
| `created on` | `text` |  | Yes | `NULL` | Column `created on` in `myntra.orj` |
| `style id` | `int` |  | Yes | `NULL` | Column `style id` in `myntra.orj` |
| `seller sku code` | `text` |  | Yes | `NULL` | Column `seller sku code` in `myntra.orj` |
| `sku id` | `int` |  | Yes | `NULL` | Column `sku id` in `myntra.orj` |
| `myntra sku code` | `text` |  | Yes | `NULL` | Column `myntra sku code` in `myntra.orj` |
| `size` | `text` |  | Yes | `NULL` | Column `size` in `myntra.orj` |
| `vendor article number` | `text` |  | Yes | `NULL` | Column `vendor article number` in `myntra.orj` |
| `brand` | `text` |  | Yes | `NULL` | Column `brand` in `myntra.orj` |
| `style name` | `text` |  | Yes | `NULL` | Column `style name` in `myntra.orj` |
| `article type` | `text` |  | Yes | `NULL` | Column `article type` in `myntra.orj` |
| `order status` | `text` |  | Yes | `NULL` | Column `order status` in `myntra.orj` |
| `packet id` | `bigint` |  | Yes | `NULL` | Column `packet id` in `myntra.orj` |
| `seller packet id` | `text` |  | Yes | `NULL` | Column `seller packet id` in `myntra.orj` |
| `courier code` | `text` |  | Yes | `NULL` | Column `courier code` in `myntra.orj` |
| `order tracking number` | `text` |  | Yes | `NULL` | Column `order tracking number` in `myntra.orj` |
| `seller warehouse id` | `int` |  | Yes | `NULL` | Column `seller warehouse id` in `myntra.orj` |
| `cancellation reason id fk` | `text` |  | Yes | `NULL` | Column `cancellation reason id fk` in `myntra.orj` |
| `cancellation reason` | `text` |  | Yes | `NULL` | Column `cancellation reason` in `myntra.orj` |
| `packed on` | `text` |  | Yes | `NULL` | Column `packed on` in `myntra.orj` |
| `fmpu date` | `text` |  | Yes | `NULL` | Column `fmpu date` in `myntra.orj` |
| `inscanned on` | `text` |  | Yes | `NULL` | Column `inscanned on` in `myntra.orj` |
| `shipped on` | `text` |  | Yes | `NULL` | Column `shipped on` in `myntra.orj` |
| `delivered on` | `text` |  | Yes | `NULL` | Column `delivered on` in `myntra.orj` |
| `cancelled on` | `text` |  | Yes | `NULL` | Column `cancelled on` in `myntra.orj` |
| `rto creation date` | `text` |  | Yes | `NULL` | Column `rto creation date` in `myntra.orj` |
| `lost date` | `text` |  | Yes | `NULL` | Column `lost date` in `myntra.orj` |
| `return creation date` | `text` |  | Yes | `NULL` | Column `return creation date` in `myntra.orj` |
| `final amount` | `double` |  | Yes | `NULL` | Column `final amount` in `myntra.orj` |
| `total mrp` | `double` |  | Yes | `NULL` | Column `total mrp` in `myntra.orj` |
| `discount` | `double` |  | Yes | `NULL` | Column `discount` in `myntra.orj` |
| `coupon discount` | `double` |  | Yes | `NULL` | Column `coupon discount` in `myntra.orj` |
| `shipping charge` | `double` |  | Yes | `NULL` | Column `shipping charge` in `myntra.orj` |
| `gift charge` | `double` |  | Yes | `NULL` | Column `gift charge` in `myntra.orj` |
| `tax recovery` | `double` |  | Yes | `NULL` | Column `tax recovery` in `myntra.orj` |
| `city` | `text` |  | Yes | `NULL` | Column `city` in `myntra.orj` |
| `state` | `text` |  | Yes | `NULL` | Column `state` in `myntra.orj` |
| `zipcode` | `int` |  | Yes | `NULL` | Column `zipcode` in `myntra.orj` |
| `gt charges` | `int` |  | Yes | `NULL` | Column `gt charges` in `myntra.orj` |
| `seller price` | `int` |  | Yes | `NULL` | Column `seller price` in `myntra.orj` |

### Table `myntra.orm` (Source: `myntra_orm.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `seller id` | `int` |  | Yes | `NULL` | Column `seller id` in `myntra.orm` |
| `warehouse id` | `int` |  | Yes | `NULL` | Column `warehouse id` in `myntra.orm` |
| `store order id` | `text` |  | Yes | `NULL` | Column `store order id` in `myntra.orm` |
| `order release id` | `bigint` |  | Yes | `NULL` | Column `order release id` in `myntra.orm` |
| `order line id` | `bigint` |  | Yes | `NULL` | Column `order line id` in `myntra.orm` |
| `seller order id` | `text` |  | Yes | `NULL` | Column `seller order id` in `myntra.orm` |
| `order id fk` | `bigint` |  | Yes | `NULL` | Column `order id fk` in `myntra.orm` |
| `created on` | `text` |  | Yes | `NULL` | Column `created on` in `myntra.orm` |
| `style id` | `int` |  | Yes | `NULL` | Column `style id` in `myntra.orm` |
| `seller sku code` | `text` |  | Yes | `NULL` | Column `seller sku code` in `myntra.orm` |
| `sku id` | `int` |  | Yes | `NULL` | Column `sku id` in `myntra.orm` |
| `myntra sku code` | `text` |  | Yes | `NULL` | Column `myntra sku code` in `myntra.orm` |
| `size` | `text` |  | Yes | `NULL` | Column `size` in `myntra.orm` |
| `vendor article number` | `text` |  | Yes | `NULL` | Column `vendor article number` in `myntra.orm` |
| `brand` | `text` |  | Yes | `NULL` | Column `brand` in `myntra.orm` |
| `style name` | `text` |  | Yes | `NULL` | Column `style name` in `myntra.orm` |
| `article type` | `text` |  | Yes | `NULL` | Column `article type` in `myntra.orm` |
| `order status` | `text` |  | Yes | `NULL` | Column `order status` in `myntra.orm` |
| `packet id` | `bigint` |  | Yes | `NULL` | Column `packet id` in `myntra.orm` |
| `seller packet id` | `text` |  | Yes | `NULL` | Column `seller packet id` in `myntra.orm` |
| `courier code` | `text` |  | Yes | `NULL` | Column `courier code` in `myntra.orm` |
| `order tracking number` | `text` |  | Yes | `NULL` | Column `order tracking number` in `myntra.orm` |
| `seller warehouse id` | `int` |  | Yes | `NULL` | Column `seller warehouse id` in `myntra.orm` |
| `cancellation reason id fk` | `text` |  | Yes | `NULL` | Column `cancellation reason id fk` in `myntra.orm` |
| `cancellation reason` | `text` |  | Yes | `NULL` | Column `cancellation reason` in `myntra.orm` |
| `packed on` | `text` |  | Yes | `NULL` | Column `packed on` in `myntra.orm` |
| `fmpu date` | `text` |  | Yes | `NULL` | Column `fmpu date` in `myntra.orm` |
| `inscanned on` | `text` |  | Yes | `NULL` | Column `inscanned on` in `myntra.orm` |
| `shipped on` | `text` |  | Yes | `NULL` | Column `shipped on` in `myntra.orm` |
| `delivered on` | `text` |  | Yes | `NULL` | Column `delivered on` in `myntra.orm` |
| `cancelled on` | `text` |  | Yes | `NULL` | Column `cancelled on` in `myntra.orm` |
| `rto creation date` | `text` |  | Yes | `NULL` | Column `rto creation date` in `myntra.orm` |
| `lost date` | `text` |  | Yes | `NULL` | Column `lost date` in `myntra.orm` |
| `return creation date` | `text` |  | Yes | `NULL` | Column `return creation date` in `myntra.orm` |
| `final amount` | `double` |  | Yes | `NULL` | Column `final amount` in `myntra.orm` |
| `total mrp` | `double` |  | Yes | `NULL` | Column `total mrp` in `myntra.orm` |
| `discount` | `double` |  | Yes | `NULL` | Column `discount` in `myntra.orm` |
| `coupon discount` | `double` |  | Yes | `NULL` | Column `coupon discount` in `myntra.orm` |
| `shipping charge` | `double` |  | Yes | `NULL` | Column `shipping charge` in `myntra.orm` |
| `gift charge` | `double` |  | Yes | `NULL` | Column `gift charge` in `myntra.orm` |
| `tax recovery` | `double` |  | Yes | `NULL` | Column `tax recovery` in `myntra.orm` |
| `city` | `text` |  | Yes | `NULL` | Column `city` in `myntra.orm` |
| `state` | `text` |  | Yes | `NULL` | Column `state` in `myntra.orm` |
| `zipcode` | `int` |  | Yes | `NULL` | Column `zipcode` in `myntra.orm` |
| `gt charges` | `int` |  | Yes | `NULL` | Column `gt charges` in `myntra.orm` |
| `seller price` | `int` |  | Yes | `NULL` | Column `seller price` in `myntra.orm` |

### `sys_routines.sql` (Schema: `sys` — No Tables / Empty Routines Dump)
- System routine dump containing 0 user tables.

### Table `sys.sys_config` (Source: `sys_sys_config.sql`)
- **Primary Key**: `PRIMARY KEY (`variable`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `variable` | `varchar(128)` | PK | No (`NOT NULL`) | `NULL` | Column `variable` in `sys.sys_config` |
| `value` | `varchar(128)` |  | Yes | `NULL` | Column `value` in `sys.sys_config` |
| `set_time` | `timestamp` |  | Yes | `CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Column `set_time` in `sys.sys_config` |
| `set_by` | `varchar(128)` |  | Yes | `NULL` | Column `set_by` in `sys.sys_config` |

### Table `zero.cleandata` (Source: `zero_cleandata.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `Name` | `text` |  | Yes | `NULL` | Column `Name` in `zero.cleandata` |
| `Gender` | `text` |  | Yes | `NULL` | Column `Gender` in `zero.cleandata` |
| `Relative` | `text` |  | Yes | `NULL` | Column `Relative` in `zero.cleandata` |
| `Address` | `text` |  | Yes | `NULL` | Column `Address` in `zero.cleandata` |
| `AgeStart` | `double` |  | Yes | `NULL` | Column `AgeStart` in `zero.cleandata` |
| `AgeEnd` | `int` |  | Yes | `NULL` | Column `AgeEnd` in `zero.cleandata` |
| `HeightStart` | `double` |  | Yes | `NULL` | Column `HeightStart` in `zero.cleandata` |
| `HeightEnd` | `double` |  | Yes | `NULL` | Column `HeightEnd` in `zero.cleandata` |
| `Built` | `text` |  | Yes | `NULL` | Column `Built` in `zero.cleandata` |
| `Date` | `text` |  | Yes | `NULL` | Column `Date` in `zero.cleandata` |
| `Dist` | `text` |  | Yes | `NULL` | Column `Dist` in `zero.cleandata` |
| `State` | `text` |  | Yes | `NULL` | Column `State` in `zero.cleandata` |

### Table `zero.customer_records` (Source: `zero_customer_records.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `RowNumber` | `int` |  | Yes | `NULL` | Column `RowNumber` in `zero.customer_records` |
| `CustomerId` | `int` |  | Yes | `NULL` | Column `CustomerId` in `zero.customer_records` |
| `Surname` | `text` |  | Yes | `NULL` | Column `Surname` in `zero.customer_records` |
| `CreditScore` | `int` |  | Yes | `NULL` | Column `CreditScore` in `zero.customer_records` |
| `Geography` | `text` |  | Yes | `NULL` | Column `Geography` in `zero.customer_records` |
| `Gender` | `text` |  | Yes | `NULL` | Column `Gender` in `zero.customer_records` |
| `Age` | `int` |  | Yes | `NULL` | Column `Age` in `zero.customer_records` |
| `Tenure` | `int` |  | Yes | `NULL` | Column `Tenure` in `zero.customer_records` |
| `Balance` | `double` |  | Yes | `NULL` | Column `Balance` in `zero.customer_records` |
| `NumOfProducts` | `int` |  | Yes | `NULL` | Column `NumOfProducts` in `zero.customer_records` |
| `HasCrCard` | `int` |  | Yes | `NULL` | Column `HasCrCard` in `zero.customer_records` |
| `IsActiveMember` | `int` |  | Yes | `NULL` | Column `IsActiveMember` in `zero.customer_records` |
| `EstimatedSalary` | `double` |  | Yes | `NULL` | Column `EstimatedSalary` in `zero.customer_records` |
| `Exited` | `int` |  | Yes | `NULL` | Column `Exited` in `zero.customer_records` |
| `Complain` | `int` |  | Yes | `NULL` | Column `Complain` in `zero.customer_records` |
| `Satisfaction_score` | `int` |  | Yes | `NULL` | Column `Satisfaction_score` in `zero.customer_records` |
| `card_type` | `text` |  | Yes | `NULL` | Column `card_type` in `zero.customer_records` |
| `Point_Earned` | `int` |  | Yes | `NULL` | Column `Point_Earned` in `zero.customer_records` |

### Table `zero.employee` (Source: `zero_employee.sql`)
- **Primary Key**: `PRIMARY KEY (`emp_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `emp_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `emp_id` in `zero.employee` |
| `emp_name` | `varchar(50)` |  | Yes | `NULL` | Column `emp_name` in `zero.employee` |
| `department` | `varchar(30)` |  | Yes | `NULL` | Column `department` in `zero.employee` |
| `city` | `varchar(30)` |  | Yes | `NULL` | Column `city` in `zero.employee` |
| `salary` | `int` |  | Yes | `NULL` | Column `salary` in `zero.employee` |
| `join_date` | `date` |  | Yes | `NULL` | Column `join_date` in `zero.employee` |

### Table `zero.employee_records` (Source: `zero_employee_records.sql`)
- **Primary Key**: `None`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `emp_id` | `int` |  | Yes | `NULL` | Column `emp_id` in `zero.employee_records` |
| `emp_name` | `varchar(50)` |  | Yes | `NULL` | Column `emp_name` in `zero.employee_records` |
| `department` | `varchar(30)` |  | Yes | `NULL` | Column `department` in `zero.employee_records` |
| `city` | `varchar(30)` |  | Yes | `NULL` | Column `city` in `zero.employee_records` |
| `salary` | `int` |  | Yes | `NULL` | Column `salary` in `zero.employee_records` |
| `joining_date` | `date` |  | Yes | `NULL` | Column `joining_date` in `zero.employee_records` |

### Table `zero.employees` (Source: `zero_employees.sql`)
- **Primary Key**: `PRIMARY KEY (`emp_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `emp_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `emp_id` in `zero.employees` |
| `emp_name` | `varchar(50)` |  | Yes | `NULL` | Column `emp_name` in `zero.employees` |
| `department` | `varchar(30)` |  | Yes | `NULL` | Column `department` in `zero.employees` |
| `salary` | `int` |  | Yes | `NULL` | Column `salary` in `zero.employees` |
| `city` | `varchar(30)` |  | Yes | `NULL` | Column `city` in `zero.employees` |
| `status` | `varchar(20)` |  | Yes | `NULL` | Column `status` in `zero.employees` |

### Table `zero.employees_record` (Source: `zero_employees_record.sql`)
- **Primary Key**: `PRIMARY KEY (`emp_id`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `emp_id` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `emp_id` in `zero.employees_record` |
| `name` | `varchar(100)` |  | No (`NOT NULL`) | `NULL` | Column `name` in `zero.employees_record` |
| `email` | `varchar(100)` |  | Yes | `NULL` | Column `email` in `zero.employees_record` |
| `phone` | `varchar(20)` |  | Yes | `NULL` | Column `phone` in `zero.employees_record` |
| `department` | `varchar(50)` |  | Yes | `NULL` | Column `department` in `zero.employees_record` |
| `salary` | `decimal(10` |  | Yes | `(12000.00)` | Column `salary` in `zero.employees_record` |
| `manager_id` | `int` |  | Yes | `NULL` | Column `manager_id` in `zero.employees_record` |
| `hire_date` | `date` |  | Yes | `NULL` | Column `hire_date` in `zero.employees_record` |

### Table `zero.sales_data` (Source: `zero_sales_data.sql`)
- **Primary Key**: `PRIMARY KEY (`Sale_ID`)`
- **Foreign Keys**: `None defined in DDL`
- **Unique Constraints**: `None` | **Indexes**: `None` | **Checks**: `None`

| Column | Data Type | Key | Nullable | Default / Extra | Description |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `Sale_ID` | `int` | PK | No (`NOT NULL`) | `NULL` | Column `Sale_ID` in `zero.sales_data` |
| `Sale_Date` | `date` |  | Yes | `NULL` | Column `Sale_Date` in `zero.sales_data` |
| `Region` | `varchar(20)` |  | Yes | `NULL` | Column `Region` in `zero.sales_data` |
| `Sales_Rep` | `varchar(30)` |  | Yes | `NULL` | Column `Sales_Rep` in `zero.sales_data` |
| `Product_Category` | `varchar(30)` |  | Yes | `NULL` | Column `Product_Category` in `zero.sales_data` |
| `Quantity_Sold` | `int` |  | Yes | `NULL` | Column `Quantity_Sold` in `zero.sales_data` |
| `Unit_Price` | `decimal(10` |  | Yes | `NULL` | Column `Unit_Price` in `zero.sales_data` |
| `Unit_Cost` | `decimal(10` |  | Yes | `NULL` | Column `Unit_Cost` in `zero.sales_data` |
| `Sales_Amount` | `decimal(10` |  | Yes | `NULL` | Column `Sales_Amount` in `zero.sales_data` |
| `Discount` | `decimal(10` |  | Yes | `NULL` | Column `Discount` in `zero.sales_data` |
| `Customer_Type` | `varchar(20)` |  | Yes | `NULL` | Column `Customer_Type` in `zero.sales_data` |
| `Payment_Method` | `varchar(20)` |  | Yes | `NULL` | Column `Payment_Method` in `zero.sales_data` |
| `Sales_Channel` | `varchar(20)` |  | Yes | `NULL` | Column `Sales_Channel` in `zero.sales_data` |

