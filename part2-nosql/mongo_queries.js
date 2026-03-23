// OP1: insertMany() — insert all 3 documents from sample_documents.json
db.products.insertMany([
  {
    "product_id": "ELEC-101",
    "name": "Pro-Gaming 4K Monitor",
    "category": "Electronics",
    "price": 28500,
    "specs": { "warranty_years": 3, "voltage": "240V", "panel": "OLED" },
    "stock": 15
  },
  {
    "product_id": "CLOT-202",
    "name": "Oversized Cotton Hoodie",
    "category": "Clothing",
    "price": 2200,
    "attributes": { "sizes": ["S", "M", "L", "XL"], "material": "100% Organic Cotton", "color": "Midnight Blue" }
  },
  {
    "product_id": "GROC-303",
    "name": "Greek Yogurt - Blueberry",
    "category": "Groceries",
    "price": 120,
    "details": { "expiry_date": "2024-12-10", "weight": "200g", "nutritional_info": { "calories": 150, "protein_g": 12 } }
  }
]);

// OP2: find() — retrieve all Electronics products with price > 20000
db.products.find({ 
  "category": "Electronics", 
  "price": { $gt: 20000 } 
});

// OP3: find() — retrieve all Groceries expiring before 2025-01-01
db.products.find({ 
  "category": "Groceries", 
  "details.expiry_date": { $lt: "2025-01-01" } 
});

// OP4: updateOne() — add a "discount_percent" field to a specific product
db.products.updateOne(
  { "product_id": "CLOT-202" },
  { $set: { "discount_percent": 20 } }
);

// OP5: createIndex() — create an index on category field and explain why
db.products.createIndex({ "category": 1 });
/* EXPLANATION: Indexing the 'category' field creates a sorted data structure (like a book index). 
Instead of checking every single document (Collection Scan), MongoDB can jump directly 
to the 'Electronics' or 'Groceries' section, making queries significantly faster 
as the catalog grows from 3 items to 3,000+.
*/