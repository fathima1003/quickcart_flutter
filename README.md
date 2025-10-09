# QuickCart – Flutter Mini E-commerce App

**QuickCart** is a **Flutter mini e-commerce app** developed following **Clean Architecture** principles and using **BLoC** for state management. The app allows users to browse products, view details, manage a shopping cart, and place orders.

---

## Demo Video

Watch the demo of the app here: [Demo Video](https://drive.google.com/file/d/1z3-7P8XrTJ2N0YuU-ZbkYJ2WQRDltjXt/view?usp=sharing)

---

## Key Features Implemented

- **Product Listing**
  - Fetches products from [FakeStore API](https://fakestoreapi.com/products)
  - Displays products in grid/list view with image, title, and price
  - Shows stock dynamically (initial stock: 50 units per product)
  - Updates stock across listing and detail screens when items are added to the cart

- **Product Details**
  - Shows image, title, description, price, and rating
  - Add to cart with quantity selection
  - Validates based on available stock

- **Cart Screen**
  - Increment/decrement or remove items
  - Shows total price dynamically
  - Persists cart locally using Hive

- **Place Order**
  - Users can place orders without payment
  - Stock and order summary update dynamically
  - No reversal of orders

- **Search, Filter & Sort**
  - Search by name, description, or ID
  - Filter by category and rating
  - Sort by price or rating (ascending/descending)

- **Summary View**
  - Displays order summary
  - Visual representation using Pie & Bar charts

- **Bonus Features**
  - Dark/Light theme support
  - Responsive design for portrait and landscape layouts

---

## Technical Stack & Tools

- **State Management:** BLoC  
- **Navigation:** auto_route  
- **Model Generation:** json_serializable  
- **Local Storage:** Hive  
