CREATE TABLE roles (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE customers (
    id INTEGER PRIMARY KEY,
    login TEXT NOT NULL UNIQUE,
    family_name TEXT NOT NULL,
    given_name TEXT NOT NULL,
    patronymic TEXT NOT NULL,
    role_id INTEGER NOT NULL REFERENCES roles(id)
) STRICT;

CREATE TABLE categories (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE sections (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    category_id INTEGER NOT NULL REFERENCES categories(id),
    UNIQUE (category_id, name)
) STRICT;

CREATE TABLE suppliers (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE products (
    id INTEGER PRIMARY KEY,
    sku TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    section_id INTEGER NOT NULL REFERENCES sections(id),
    supplier_id INTEGER NOT NULL REFERENCES suppliers(id),
    photo TEXT,
    description TEXT NOT NULL,
    price INTEGER NOT NULL CHECK (price >= 0)
) STRICT;

CREATE TABLE materials (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE composition (
    product_id INTEGER NOT NULL REFERENCES products(id),
    material_id INTEGER NOT NULL REFERENCES materials(id),
    PRIMARY KEY (product_id, material_id)
) STRICT, WITHOUT ROWID;

CREATE TABLE variants (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE inventory (
    product_id INTEGER NOT NULL REFERENCES products(id),
    variant_id INTEGER NOT NULL REFERENCES variants(id),
    quantity INTEGER NOT NULL CHECK (quantity >= 0),
    PRIMARY KEY (product_id, variant_id)
) STRICT, WITHOUT ROWID;

CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    number INTEGER NOT NULL UNIQUE,
    customer_id INTEGER NOT NULL REFERENCES customers(id),
    placed_on TEXT NOT NULL CHECK (date(placed_on, '+0 days') IS placed_on)
) STRICT;

CREATE TABLE order_lines (
    order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    line_number INTEGER NOT NULL CHECK (line_number > 0),
    product_id INTEGER NOT NULL,
    variant_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price INTEGER NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (order_id, line_number),
    FOREIGN KEY (product_id, variant_id) REFERENCES inventory(product_id, variant_id)
) STRICT, WITHOUT ROWID;

CREATE INDEX orders_placed_on_idx ON orders(placed_on);
CREATE INDEX order_lines_product_idx ON order_lines(product_id, variant_id, order_id);
