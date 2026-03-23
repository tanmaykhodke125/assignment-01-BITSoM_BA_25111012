## Anomaly Analysis

### Insert Anomaly
In the flat `orders_flat.csv`, we cannot add a new Sales Representative (e.g., 'Sanya M') to the system until she makes her first sale. We have no place to store her email or office address without an `order_id`.

### Update Anomaly
**Example:** 'Deepak Joshi' (SR01) is linked to multiple orders like `ORD1114` and `ORD1153`. If his office address changes, we must manually update every single row. If we miss one, the database will show him working in two different locations.

### Delete Anomaly
**Example:** If we delete `ORD1027`, which is the only record for 'Notebook' (P004), we lose all information about that product (its category and price) because that data only exists within the order row.

## Normalization Justification
Normalization is not over-engineering; it is essential for data integrity. By splitting the 187-row flat file into four distinct tables (Customers, Products, SalesReps, and Orders), we achieve **Third Normal Form (3NF)**. 

In a flat table, a customer's city is repeated every time they buy something. In my normalized schema, 'Priya Sharma's' city is stored exactly once. This eliminates redundancy and ensures that an update to a customer's profile or a product's price happens in one single place, preventing the "Update Anomalies" that would otherwise plague a growing dataset of 187+ records.