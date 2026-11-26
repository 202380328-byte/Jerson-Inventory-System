CREATE DATABASE IF NOT EXISTS jerson_inventory CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE jerson_inventory;
SET FOREIGN_KEY_CHECKS=0;
DROP VIEW IF EXISTS vw_inventory_stock;
DROP TABLE IF EXISTS stock_movements;
DROP TABLE IF EXISTS stock_batches;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS product_code_sequence;
DROP TABLE IF EXISTS suppliers;
DROP TABLE IF EXISTS categories;
SET FOREIGN_KEY_CHECKS=1;

CREATE TABLE categories (category_id INT AUTO_INCREMENT PRIMARY KEY, category_name VARCHAR(100) NOT NULL UNIQUE) ENGINE=InnoDB;
CREATE TABLE suppliers (supplier_id INT AUTO_INCREMENT PRIMARY KEY, supplier_name VARCHAR(150) NOT NULL, contact_person VARCHAR(100) DEFAULT NULL, phone VARCHAR(30) DEFAULT NULL, address VARCHAR(255) DEFAULT NULL, notes VARCHAR(255) DEFAULT NULL) ENGINE=InnoDB;
CREATE TABLE products (
 product_id INT AUTO_INCREMENT PRIMARY KEY,
 product_code VARCHAR(20) NULL UNIQUE,
 product_name VARCHAR(150) NOT NULL,
 category_id INT DEFAULT NULL,
 supplier_id INT DEFAULT NULL,
 unit VARCHAR(30) NOT NULL DEFAULT 'pcs',
 cost_price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
 selling_price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
 reorder_level INT NOT NULL DEFAULT 5,
 description TEXT,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE SET NULL,
 CONSTRAINT fk_products_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE SET NULL,
 CONSTRAINT chk_products_cost CHECK (cost_price >= 0),
 CONSTRAINT chk_products_reorder CHECK (reorder_level >= 0)
) ENGINE=InnoDB;
CREATE TABLE product_code_sequence (sequence_id INT AUTO_INCREMENT PRIMARY KEY) ENGINE=InnoDB;
CREATE TABLE stock_batches (
 batch_id INT AUTO_INCREMENT PRIMARY KEY,
 product_id INT NOT NULL,
 batch_number VARCHAR(100) DEFAULT NULL,
 quantity_received INT NOT NULL,
 quantity_remaining INT NOT NULL,
 purchase_date DATE DEFAULT NULL,
 expiration_date DATE DEFAULT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_batches_product FOREIGN KEY (product_id) REFERENCES products(product_id),
 CONSTRAINT chk_batch_received CHECK (quantity_received >= 0),
 CONSTRAINT chk_batch_remaining CHECK (quantity_remaining >= 0),
 CONSTRAINT chk_batch_not_over_received CHECK (quantity_remaining <= quantity_received),
 CONSTRAINT chk_batch_dates CHECK (expiration_date IS NULL OR purchase_date IS NULL OR expiration_date >= purchase_date)
) ENGINE=InnoDB;
CREATE TABLE stock_movements (
 movement_id INT AUTO_INCREMENT PRIMARY KEY,
 product_id INT NOT NULL,
 batch_id INT DEFAULT NULL,
 movement_type ENUM('IN','OUT') NOT NULL,
 quantity INT NOT NULL,
 notes VARCHAR(255) DEFAULT NULL,
 movement_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_movements_product FOREIGN KEY (product_id) REFERENCES products(product_id),
 CONSTRAINT fk_movements_batch FOREIGN KEY (batch_id) REFERENCES stock_batches(batch_id),
 CONSTRAINT chk_movement_quantity CHECK (quantity > 0)
) ENGINE=InnoDB;
DELIMITER //
CREATE TRIGGER trg_products_generate_code
BEFORE INSERT ON products
FOR EACH ROW
BEGIN
 IF NEW.product_code IS NULL OR NEW.product_code = '' THEN
  INSERT INTO product_code_sequence VALUES (NULL);
  SET NEW.product_code = CONCAT('ITEM-', LPAD(LAST_INSERT_ID(), 4, '0'));
 END IF;
END//
DELIMITER ;

INSERT INTO categories(category_name) VALUES ('Frozen and Ready-to-Cook'), ('Flour and Dry Ingredients'), ('Cooking Oils'), ('Sauces and Condiments'), ('Seasonings'), ('Fresh Ingredients'), ('Packaging Supplies');
INSERT INTO suppliers(supplier_name, address, notes) VALUES ('Local Public Market', 'Public market; exact stall/vendor not specified', 'Placeholder supplier record for ingredients and supplies bought at the palengke.');

INSERT INTO products(product_name, category_id, supplier_id, unit, cost_price, selling_price, reorder_level, description) VALUES
('Salt (Asin)', 5, 1, 'kg', 35.00, 0.00, 2, 'Salt used for food preparation'),
('Sugar (Asukal)', 5, 1, 'kg', 75.00, 0.00, 3, 'Sugar used for food preparation'),
('Flour (Harina)', 2, 1, 'kg', 60.00, 0.00, 3, 'Flour used for coating and preparation'),
('Cooking Oil', 3, 1, 'liter', 100.00, 0.00, 5, 'Cooking oil used for frying'),
('Soy Sauce (Toyo)', 4, 1, 'bottle', 25.00, 0.00, 5, 'Soy sauce used for seasoning'),
('Vinegar (Suka)', 4, 1, 'bottle', 20.00, 0.00, 5, 'Vinegar used for dipping sauce'),
('Cornstarch', 2, 1, 'kg', 65.00, 0.00, 2, 'Cornstarch used for food preparation'),
('Food Color', 5, 1, 'pack', 15.00, 0.00, 2, 'Food coloring used for food preparation'),
('Egg', 6, 1, 'piece', 9.00, 0.00, 12, 'Eggs used for food preparation'),
('Kikiam', 1, 1, 'pack', 90.00, 0.00, 5, 'Kikiam for streetfood selling'),
('Food Wraps / Rollbag', 7, 1, 'pack', 35.00, 0.00, 5, 'Food wrapping and takeaway packaging'),
('8 oz Cup', 7, 1, 'pack', 45.00, 0.00, 5, 'Eight-ounce cups for serving'),
('Sauces', 4, 1, 'bottle', 45.00, 0.00, 4, 'Ready-to-use sauces for streetfood'),
('Onion', 6, 1, 'kg', 110.00, 0.00, 3, 'Fresh onion used for cooking'),
('Ginisa Mix', 5, 1, 'pack', 8.00, 0.00, 3, 'Seasoning mix used for cooking');

INSERT INTO stock_batches(product_id,batch_number,quantity_received,quantity_remaining,purchase_date,expiration_date) VALUES
(1, 'BATCH-001', 20, 20, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 90 DAY)),
(2, 'BATCH-002', 10, 10, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 91 DAY)),
(3, 'BATCH-003', 15, 15, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 92 DAY)),
(4, 'BATCH-004', 10, 10, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 93 DAY)),
(5, 'BATCH-005', 12, 12, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 94 DAY)),
(6, 'BATCH-006', 12, 12, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 95 DAY)),
(7, 'BATCH-007', 8, 8, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 96 DAY)),
(8, 'BATCH-008', 5, 5, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 97 DAY)),
(9, 'BATCH-009', 30, 30, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 22 DAY)),
(10, 'BATCH-010', 10, 10, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 23 DAY)),
(11, 'BATCH-011', 10, 10, CURDATE(), NULL),
(12, 'BATCH-012', 10, 10, CURDATE(), NULL),
(13, 'BATCH-013', 8, 8, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 102 DAY)),
(14, 'BATCH-014', 5, 5, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 17 DAY)),
(15, 'BATCH-015', 10, 10, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 104 DAY)),
(1, 'BATCH-016', 22, 22, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 105 DAY)),
(2, 'BATCH-017', 12, 12, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 106 DAY)),
(3, 'BATCH-018', 17, 17, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 107 DAY)),
(4, 'BATCH-019', 12, 12, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 108 DAY)),
(5, 'BATCH-020', 14, 14, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 109 DAY)),
(6, 'BATCH-021', 14, 14, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 110 DAY)),
(7, 'BATCH-022', 10, 10, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 111 DAY)),
(8, 'BATCH-023', 7, 7, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 112 DAY)),
(9, 'BATCH-024', 32, 32, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 17 DAY)),
(10, 'BATCH-025', 12, 12, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 18 DAY)),
(11, 'BATCH-026', 12, 12, CURDATE(), NULL),
(12, 'BATCH-027', 12, 12, CURDATE(), NULL),
(13, 'BATCH-028', 10, 10, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 117 DAY)),
(14, 'BATCH-029', 7, 7, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 22 DAY)),
(15, 'BATCH-030', 12, 12, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 119 DAY)),
(1, 'BATCH-031', 24, 24, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 90 DAY)),
(2, 'BATCH-032', 14, 14, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 91 DAY)),
(3, 'BATCH-033', 19, 19, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 92 DAY)),
(4, 'BATCH-034', 14, 14, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 93 DAY)),
(5, 'BATCH-035', 16, 16, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 94 DAY)),
(6, 'BATCH-036', 16, 16, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 95 DAY)),
(7, 'BATCH-037', 12, 12, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 96 DAY)),
(8, 'BATCH-038', 9, 9, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 97 DAY)),
(9, 'BATCH-039', 34, 34, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 22 DAY)),
(10, 'BATCH-040', 14, 14, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 23 DAY));

INSERT INTO stock_movements(product_id,batch_id,movement_type,quantity,notes) VALUES
(1, 1, 'IN', 20, 'Opening sample stock - replace with actual purchase quantity'),
(2, 2, 'IN', 10, 'Opening sample stock - replace with actual purchase quantity'),
(3, 3, 'IN', 15, 'Opening sample stock - replace with actual purchase quantity'),
(4, 4, 'IN', 10, 'Opening sample stock - replace with actual purchase quantity'),
(5, 5, 'IN', 12, 'Opening sample stock - replace with actual purchase quantity'),
(6, 6, 'IN', 12, 'Opening sample stock - replace with actual purchase quantity'),
(7, 7, 'IN', 8, 'Opening sample stock - replace with actual purchase quantity'),
(8, 8, 'IN', 5, 'Opening sample stock - replace with actual purchase quantity'),
(9, 9, 'IN', 30, 'Opening sample stock - replace with actual purchase quantity'),
(10, 10, 'IN', 10, 'Opening sample stock - replace with actual purchase quantity'),
(11, 11, 'IN', 10, 'Opening sample stock - replace with actual purchase quantity'),
(12, 12, 'IN', 10, 'Opening sample stock - replace with actual purchase quantity'),
(13, 13, 'IN', 8, 'Opening sample stock - replace with actual purchase quantity'),
(14, 14, 'IN', 5, 'Opening sample stock - replace with actual purchase quantity'),
(15, 15, 'IN', 10, 'Opening sample stock - replace with actual purchase quantity'),
(1, 16, 'IN', 22, 'Opening sample stock - replace with actual purchase quantity'),
(2, 17, 'IN', 12, 'Opening sample stock - replace with actual purchase quantity'),
(3, 18, 'IN', 17, 'Opening sample stock - replace with actual purchase quantity'),
(4, 19, 'IN', 12, 'Opening sample stock - replace with actual purchase quantity'),
(5, 20, 'IN', 14, 'Opening sample stock - replace with actual purchase quantity'),
(6, 21, 'IN', 14, 'Opening sample stock - replace with actual purchase quantity'),
(7, 22, 'IN', 10, 'Opening sample stock - replace with actual purchase quantity'),
(8, 23, 'IN', 7, 'Opening sample stock - replace with actual purchase quantity'),
(9, 24, 'IN', 32, 'Opening sample stock - replace with actual purchase quantity'),
(10, 25, 'IN', 12, 'Opening sample stock - replace with actual purchase quantity'),
(11, 26, 'IN', 12, 'Opening sample stock - replace with actual purchase quantity'),
(12, 27, 'IN', 12, 'Opening sample stock - replace with actual purchase quantity'),
(13, 28, 'IN', 10, 'Opening sample stock - replace with actual purchase quantity'),
(14, 29, 'IN', 7, 'Opening sample stock - replace with actual purchase quantity'),
(15, 30, 'IN', 12, 'Opening sample stock - replace with actual purchase quantity'),
(1, 31, 'IN', 24, 'Opening sample stock - replace with actual purchase quantity'),
(2, 32, 'IN', 14, 'Opening sample stock - replace with actual purchase quantity'),
(3, 33, 'IN', 19, 'Opening sample stock - replace with actual purchase quantity'),
(4, 34, 'IN', 14, 'Opening sample stock - replace with actual purchase quantity'),
(5, 35, 'IN', 16, 'Opening sample stock - replace with actual purchase quantity'),
(6, 36, 'IN', 16, 'Opening sample stock - replace with actual purchase quantity'),
(7, 37, 'IN', 12, 'Opening sample stock - replace with actual purchase quantity'),
(8, 38, 'IN', 9, 'Opening sample stock - replace with actual purchase quantity'),
(9, 39, 'IN', 34, 'Opening sample stock - replace with actual purchase quantity'),
(10, 40, 'IN', 14, 'Opening sample stock - replace with actual purchase quantity');

CREATE VIEW vw_inventory_stock AS
SELECT p.product_id, p.product_code, p.product_name, c.category_name,
       s.supplier_name, p.unit, p.reorder_level,
       COALESCE(SUM(sb.quantity_remaining), 0) AS total_stock
FROM products p
LEFT JOIN categories c ON c.category_id = p.category_id
LEFT JOIN suppliers s ON s.supplier_id = p.supplier_id
LEFT JOIN stock_batches sb ON sb.product_id = p.product_id
GROUP BY p.product_id, p.product_code, p.product_name, c.category_name,
         s.supplier_name, p.unit, p.reorder_level;

-- Multi-table JOIN example
SELECT p.product_name, c.category_name, s.supplier_name
FROM products p
LEFT JOIN categories c ON c.category_id = p.category_id
LEFT JOIN suppliers s ON s.supplier_id = p.supplier_id;

-- GROUP BY and HAVING example
SELECT p.product_name, SUM(sb.quantity_remaining) AS total_stock
FROM products p JOIN stock_batches sb ON sb.product_id = p.product_id
GROUP BY p.product_id, p.product_name
HAVING SUM(sb.quantity_remaining) >= 10;

-- Subquery example
SELECT product_name FROM products
WHERE product_id IN (
 SELECT product_id FROM stock_batches
 GROUP BY product_id HAVING SUM(quantity_remaining) < 10
);

-- Constraint test (expected to be rejected; run separately)
-- INSERT INTO stock_movements(product_id, batch_id, movement_type, quantity)
-- VALUES (1, 1, 'OUT', 0);

-- Transaction example (run separately on test data)
-- START TRANSACTION;
-- UPDATE stock_batches SET quantity_remaining = quantity_remaining - 1
-- WHERE batch_id = 1 AND quantity_remaining >= 1;
-- INSERT INTO stock_movements(product_id, batch_id, movement_type, quantity, notes)
-- VALUES (1, 1, 'OUT', 1, 'Transaction demonstration');
-- COMMIT;
