#!/usr/bin/env python3
"""Собирает SQLite-базу «Тропы» из исходной Shop.db."""

import argparse
import sqlite3
from collections import defaultdict
from contextlib import closing
from datetime import datetime
from decimal import Decimal
from pathlib import Path
from tempfile import TemporaryDirectory

DATA = Path(__file__).resolve().parents[1] / 'database'
TRANSFER = '''
INSERT INTO roles SELECT RoleID, Role FROM uploaded.Roles;
INSERT INTO customers
SELECT UserID, Login, Surname, Name, Otchestvo, RoleID FROM uploaded.Users;
INSERT INTO categories SELECT CategoryID, Category FROM uploaded.Categories;
INSERT INTO sections
SELECT DISTINCT s.SubcategoryID, s.Subcategory, p.CategoryID
FROM uploaded.Subcategories AS s
LEFT JOIN uploaded.Products AS p ON p.SubcategoryID = s.SubcategoryID;
INSERT INTO suppliers SELECT SupplierID, Supplier FROM uploaded.Suppliers;
INSERT INTO products
SELECT ProductID, Article, ProductName, SubcategoryID, SupplierID,
       NULLIF(trim(Photo), ''), Discription, minor_units(Price)
FROM uploaded.Products;
INSERT INTO materials SELECT MaterialID, Materials FROM uploaded.Materials;
INSERT INTO composition SELECT ProductID, MaterialID FROM uploaded.ProductMaterials;
INSERT INTO variants SELECT IspolnenieID, Ispolnenie FROM uploaded.Variants;
INSERT INTO inventory SELECT ProductID, IspolnenieID, InStock FROM uploaded.StockItems;
INSERT INTO orders
SELECT n.OrderID, n.OrderNumber, o.UserID, iso_date(o.OrderData)
FROM uploaded.OrderNumbers AS n
LEFT JOIN (SELECT DISTINCT OrderID, UserID, OrderData FROM uploaded.Orders) AS o
USING (OrderID);
INSERT INTO order_lines
SELECT OrderID, row_number() OVER (PARTITION BY OrderID ORDER BY rowid),
       ProductID, IspolnenieID, Kolichestvo, minor_units(PriceForOne)
FROM uploaded.Orders;
'''


def minor_units(value: str) -> int:
    amount = Decimal(''.join(value.split()).replace(',', '.')) * 100
    if not amount.is_finite() or amount != amount.to_integral_value():
        raise ValueError(f'Некорректная цена: {value!r}')
    return int(amount)


def iso_date(value: str) -> str:
    return datetime.strptime(value, '%d.%m.%Y').date().isoformat()


def check_source(connection: sqlite3.Connection) -> None:
    if connection.execute('PRAGMA uploaded.foreign_key_check').fetchone():
        raise ValueError('В исходной базе нарушены внешние ключи.')
    conflict = connection.execute('''
        SELECT 1 FROM uploaded.Orders AS o
        JOIN uploaded.Products AS p USING (ProductID)
        WHERE o.CategoryID IS NOT p.CategoryID OR o.SupplierID IS NOT p.SupplierID
        UNION ALL
        SELECT 1 FROM uploaded.StockItems AS i
        JOIN uploaded.Products AS p USING (ProductID)
        WHERE i.SupplierID IS NOT p.SupplierID
        LIMIT 1
    ''').fetchone()
    if conflict:
        raise ValueError('Справочники товара и строк остатков или заказов расходятся.')


def write_dump(connection: sqlite3.Connection, schema: str, destination: Path) -> None:
    rows = defaultdict(list)
    for statement in connection.iterdump():
        if statement.startswith('INSERT INTO '):
            table, _, _ = statement.partition(' VALUES(')
            rows[table].append(statement)
    with destination.open('w', encoding='utf-8', newline='\n') as dump:
        dump.write(f'PRAGMA foreign_keys = ON;\nBEGIN;\n\n{schema}\n')
        for (table,) in connection.execute("SELECT name FROM sqlite_schema WHERE type='table' ORDER BY rowid"):
            statements = rows[f'INSERT INTO "{table}"']
            if statements:
                dump.write('\n'.join(statements) + '\n\n')
        dump.write('COMMIT;\n')


def prepare(source: Path, database: Path, dump: Path) -> None:
    if len({file.resolve() for file in (source, database, dump)}) != 3:
        raise ValueError('Исходная база, рабочая база и SQL должны быть разными файлами.')
    schema = (DATA / 'schema.sql').read_text(encoding='utf-8')
    with TemporaryDirectory(dir=database.parent) as temp:
        built = Path(temp) / database.name
        with closing(sqlite3.connect(built, uri=True)) as connection:
            connection.execute('PRAGMA foreign_keys = ON')
            connection.execute('ATTACH DATABASE ? AS uploaded', (source.resolve().as_uri() + '?mode=ro',))
            connection.create_function('minor_units', 1, minor_units, deterministic=True)
            connection.create_function('iso_date', 1, iso_date, deterministic=True)
            check_source(connection)
            connection.executescript(f'BEGIN;\n{schema}\n{TRANSFER}\nCOMMIT;')
            if connection.execute('PRAGMA foreign_key_check').fetchone():
                raise ValueError('В рабочей базе нарушены внешние ключи.')
            write_dump(connection, schema, dump)
        built.replace(database)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, default=DATA / 'source' / 'Shop.db')
    parser.add_argument('--database', type=Path, default=DATA / 'Shop.db')
    parser.add_argument('--sql', type=Path, default=DATA / 'shop.sql')
    args = parser.parse_args()
    try:
        prepare(args.source, args.database, args.sql)
    except (OSError, sqlite3.Error, ValueError) as error:
        parser.exit(1, f'{error}\n')


if __name__ == '__main__':
    main()
