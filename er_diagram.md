# FoodRush ER diagram

Open the preview with **Ctrl+Shift+V** (Mac: Cmd+Shift+V) to see the diagram while you edit.

```mermaid
erDiagram
    %% Exercise 7: complete this ER diagram of the FoodRush database.
    %% 1. Two relationships are done. Add the other FOUR (orders-customers, orders-riders, orders-order_items, dishes-order_items).
    %% 2. Two entities are done. Add the other FOUR with all their columns, marking PK and FK.
    %% Cardinality symbols:  ||  exactly one   |o  zero or one   |{  one or many   o{  zero or many
    CUSTOMERS ||--o{ ORDERS : places
    RESTAURANTS ||--o{ ORDERS : receives
    RESTAURANTS ||--o{ DISHES : serves
    RIDERS o|--o{ ORDERS : delivers
    ORDERS ||--o{ ORDER_ITEMS : contains
    DISHES ||--o{ ORDER_ITEMS : includes
    

    RESTAURANTS {
        int restaurant_id PK
        varchar name
        varchar cuisine
        varchar city
        varchar area
        numeric rating
        date joined_on
    }
    CUSTOMERS {
        int customer_id PK
        varchar name
        varchar city
        varchar area
        varchar segment
        date signup_date
    }
    ORDER_ITEMS {
        int order_id PK, FK
        int dish_id PK, FK
        int qty
        numeric unit_price
    }
    ORDERS {
        int order_id PK
        int customer_id FK
        int restaurant_id FK
        int rider_id FK
        timestamp order_ts
        varchar status
        varchar payment_mode
        int delivery_minutes
        int customer_rating
    }
    RIDERS {
        int rider_id PK
        varchar name
        varchar vehicle
        date joined_on
    }
    DISHES {
        int dish_id PK
        int restaurant_id FK
        varchar dish_name
        varchar category
        boolean is_veg
        numeric price
    }
```
