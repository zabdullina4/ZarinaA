PRAGMA foreign_keys = ON;
BEGIN;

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

INSERT INTO "roles" VALUES(1,'Администратор');
INSERT INTO "roles" VALUES(2,'Менеджер');
INSERT INTO "roles" VALUES(3,'Авторизованный пользователь');

INSERT INTO "customers" VALUES(1,'m.belov','Белов','Максим','Андреевич',1);
INSERT INTO "customers" VALUES(2,'a.smirnova','Смирнова','Алёна','Игоревна',1);
INSERT INTO "customers" VALUES(3,'r.ushakov','Ушаков','Роман','Олегович',1);
INSERT INTO "customers" VALUES(4,'t.gromova','Громова','Тамара','Ильинична',1);
INSERT INTO "customers" VALUES(5,'o.nosova','Носова','Ольга','Павловна',2);
INSERT INTO "customers" VALUES(6,'g.efimov','Ефимов','Глеб','Петрович',2);
INSERT INTO "customers" VALUES(7,'v.kirsanov','Кирсанов','Вадим','Ильич',2);
INSERT INTO "customers" VALUES(8,'v.mironova','Миронова','Вера','Юрьевна',2);
INSERT INTO "customers" VALUES(9,'l.mazur','Мазур','Лев','Антонович',2);
INSERT INTO "customers" VALUES(10,'m.sinitsyna','Синицына','Марина','Даниловна',2);
INSERT INTO "customers" VALUES(11,'a.chernov','Чернов','Андрей','Борисович',2);
INSERT INTO "customers" VALUES(12,'l.drozdova','Дроздова','Лидия','Викторовна',3);
INSERT INTO "customers" VALUES(13,'p.safonov','Сафонов','Павел','Григорьевич',3);
INSERT INTO "customers" VALUES(14,'a.tikhonova','Тихонова','Анна','Дмитриевна',3);
INSERT INTO "customers" VALUES(15,'o.zimin','Зимин','Олег','Романович',3);
INSERT INTO "customers" VALUES(16,'i.korneva','Корнева','Инга','Олеговна',3);
INSERT INTO "customers" VALUES(17,'i.vlasov','Власов','Иван','Денисович',3);
INSERT INTO "customers" VALUES(18,'i.gorina','Горина','Ирина','Владимировна',3);
INSERT INTO "customers" VALUES(19,'a.davydov','Давыдов','Артур','Витальевич',3);
INSERT INTO "customers" VALUES(20,'n.borisova','Борисова','Нина','Сергеевна',3);

INSERT INTO "categories" VALUES(1,'Рюкзаки');
INSERT INTO "categories" VALUES(2,'Укрытия');
INSERT INTO "categories" VALUES(3,'Спальное снаряжение');

INSERT INTO "sections" VALUES(1,'Однодневные рюкзаки',1);
INSERT INTO "sections" VALUES(2,'Треккинговые рюкзаки',1);
INSERT INTO "sections" VALUES(3,'Палатки',2);
INSERT INTO "sections" VALUES(4,'Тенты',2);
INSERT INTO "sections" VALUES(5,'Спальные мешки',3);
INSERT INTO "sections" VALUES(6,'Коврики',3);

INSERT INTO "suppliers" VALUES(1,'Лесная артель');
INSERT INTO "suppliers" VALUES(2,'Речной берег');
INSERT INTO "suppliers" VALUES(3,'Земляника');
INSERT INTO "suppliers" VALUES(4,'Скальный двор');
INSERT INTO "suppliers" VALUES(5,'Белый склон');
INSERT INTO "suppliers" VALUES(6,'Вольный ветер');
INSERT INTO "suppliers" VALUES(7,'Северная нить');
INSERT INTO "suppliers" VALUES(8,'Тихий лагерь');

INSERT INTO "products" VALUES(1,'TR-001','Рюкзак «Мох»',1,1,'TR-001.png','Компактный рюкзак с округлой молнией и мягкими лямками для коротких выходов.',349000);
INSERT INTO "products" VALUES(2,'TR-002','Рюкзак «Быстрина»',1,2,'TR-002.png','Передняя эластичная шнуровка удерживает ветровку на переходе.',428000);
INSERT INTO "products" VALUES(3,'TR-003','Рюкзак «Листопад»',1,3,'TR-003.png','Боковые карманы для фляг и передний карман с изогнутой молнией.',386000);
INSERT INTO "products" VALUES(4,'TR-004','Рюкзак «Черника»',1,1,'TR-004.png','Вход в основное отделение сворачивается и фиксируется ремнём.',512000);
INSERT INTO "products" VALUES(5,'TR-005','Рюкзак «Зарница»',1,2,'TR-005.png','Основное отделение открывается по периметру для удобной укладки вещей.',475000);
INSERT INTO "products" VALUES(6,'TR-006','Рюкзак «Перевал»',2,4,'TR-006.png','Верхний клапан и фронтальный сетчатый карман для вещей в дороге.',888000);
INSERT INTO "products" VALUES(7,'TR-007','Рюкзак «Горизонт»',2,5,'TR-007.png','Два объёмных боковых кармана и регулируемая спинка.',1249000);
INSERT INTO "products" VALUES(8,'TR-008','Рюкзак «Лесник»',2,1,'TR-008.png','Сворачиваемая горловина защищает содержимое от брызг.',1098000);
INSERT INTO "products" VALUES(9,'TR-009','Рюкзак «Рассвет»',2,3,'TR-009.png','Клапан регулируется по высоте, на поясном ремне предусмотрены карманы.',1376000);
INSERT INTO "products" VALUES(10,'TR-010','Рюкзак «Камень»',2,4,'TR-010.png','Боковые стяжки фиксируют груз, широкий пояс распределяет нагрузку.',1485000);
INSERT INTO "products" VALUES(11,'TR-011','Палатка «Роща»',3,5,'TR-011.png','Самонесущая полусфера с перекрёстными дугами и тамбуром.',1120000);
INSERT INTO "products" VALUES(12,'TR-012','Палатка «Песчаник»',3,6,'TR-012.png','Туннельная конструкция на трёх дугах с торцевым входом.',1584000);
INSERT INTO "products" VALUES(13,'TR-013','Палатка «Седловина»',3,4,'TR-013.png','Низкий купол с перекрёстными дугами и тамбуром для снаряжения.',2249000);
INSERT INTO "products" VALUES(14,'TR-014','Палатка «Уголёк»',3,7,'TR-014.png','Двухслойная полусфера с боковым тамбуром.',1356000);
INSERT INTO "products" VALUES(15,'TR-015','Палатка «Слобода»',3,8,'TR-015.png','Высокая кемпинговая палатка с почти вертикальными стенками.',2690000);
INSERT INTO "products" VALUES(16,'TR-016','Палатка «Ельник»',3,5,'TR-016.png','Туннельная палатка с удлинённым передним тамбуром для рюкзаков.',1870000);
INSERT INTO "products" VALUES(17,'TR-017','Тент «Жнивьё»',4,6,'TR-017.png','Прямоугольное полотнище для двускатной установки между опорами.',420000);
INSERT INTO "products" VALUES(18,'TR-018','Тент «Поляна»',4,8,'TR-018.png','Шестиугольный тент с усиленными точками крепления растяжек.',568000);
INSERT INTO "products" VALUES(19,'TR-019','Тент «Терракота»',4,3,'TR-019.png','Квадратный тент с центральной петлёй можно установить домиком.',648000);
INSERT INTO "products" VALUES(20,'TR-020','Тент «Стриж»',4,2,'TR-020.png','Ромбовидное укрытие с двумя основными точками подвеса.',517000);
INSERT INTO "products" VALUES(21,'TR-021','Тент «Дюна»',4,8,'TR-021.png','Широкий групповой навес на четырёх опорах.',982000);
INSERT INTO "products" VALUES(22,'TR-022','Спальник «Озеро»',5,7,'TR-022.png','Кокон с капюшоном и поперечными секциями утеплителя.',768000);
INSERT INTO "products" VALUES(23,'TR-023','Спальник «Костёр»',5,5,'TR-023.png','Тёплый кокон с диагональной стёжкой и планкой вдоль молнии.',895000);
INSERT INTO "products" VALUES(24,'TR-024','Спальник «Опушка»',5,1,'TR-024.png','Прямоугольный мешок расстёгивается в одеяло.',593000);
INSERT INTO "products" VALUES(25,'TR-025','Спальник «Сумерки»',5,7,'TR-025.png','Зауженный кокон с регулируемым капюшоном и мягкой подкладкой.',928000);
INSERT INTO "products" VALUES(26,'TR-026','Спальник «Морошка»',5,3,'TR-026.png','Мешок-одеяло с боковой молнией и карманом для мелочей.',624000);
INSERT INTO "products" VALUES(27,'TR-027','Коврик «Лишайник»',6,1,'TR-027.png','Ячеистый складной коврик собирается гармошкой.',189000);
INSERT INTO "products" VALUES(28,'TR-028','Коврик «Волна»',6,2,'TR-028.png','Надувной прямоугольный коврик с поперечными камерами и клапаном.',497000);
INSERT INTO "products" VALUES(29,'TR-029','Коврик «Глина»',6,8,'TR-029.png','Самонадувающийся коврик с округлыми углами и поворотным клапаном.',546000);
INSERT INTO "products" VALUES(30,'TR-030','Коврик «Олива»',6,6,'TR-030.png','Гладкий пенополиэтиленовый коврик сворачивается в рулон.',132000);
INSERT INTO "products" VALUES(31,'TR-031','Коврик «Слива»',6,7,NULL,'Зауженный надувной коврик с продольными камерами.',648000);

INSERT INTO "materials" VALUES(1,'Полиэстер 420D');
INSERT INTO "materials" VALUES(2,'сетчатая подкладка');
INSERT INTO "materials" VALUES(3,'эластичный шнур');
INSERT INTO "materials" VALUES(4,'Нейлон 210D рипстоп');
INSERT INTO "materials" VALUES(5,'Полиэстер 450D');
INSERT INTO "materials" VALUES(6,'сетка');
INSERT INTO "materials" VALUES(7,'Полиэстер с полиуретановой пропиткой');
INSERT INTO "materials" VALUES(8,'полиэстер');
INSERT INTO "materials" VALUES(9,'Нейлон 330D');
INSERT INTO "materials" VALUES(10,'Нейлон 420D');
INSERT INTO "materials" VALUES(11,'Полиэстер 600D');
INSERT INTO "materials" VALUES(12,'алюминиевые латы');
INSERT INTO "materials" VALUES(13,'Нейлон рипстоп 420D');
INSERT INTO "materials" VALUES(14,'Нейлон 500D');
INSERT INTO "materials" VALUES(15,'вспененный полиэтилен');
INSERT INTO "materials" VALUES(16,'Полиэстер 68D');
INSERT INTO "materials" VALUES(17,'дуги из алюминия');
INSERT INTO "materials" VALUES(18,'Полиэстер 75D');
INSERT INTO "materials" VALUES(19,'дуги из дюралюминия');
INSERT INTO "materials" VALUES(20,'Силиконизированный нейлон');
INSERT INTO "materials" VALUES(21,'алюминий');
INSERT INTO "materials" VALUES(22,'Полиэстер 190T');
INSERT INTO "materials" VALUES(23,'стальной каркас');
INSERT INTO "materials" VALUES(24,'Нейлон 70D с пропиткой');
INSERT INTO "materials" VALUES(25,'Полиэстер рипстоп');
INSERT INTO "materials" VALUES(26,'полиуретановое покрытие');
INSERT INTO "materials" VALUES(27,'Нейлон 70D');
INSERT INTO "materials" VALUES(28,'стропа');
INSERT INTO "materials" VALUES(29,'Полиэстер 210T с пропиткой');
INSERT INTO "materials" VALUES(30,'Силиконизированный нейлон 40D');
INSERT INTO "materials" VALUES(31,'Полиэстер 300D');
INSERT INTO "materials" VALUES(32,'стальные стойки');
INSERT INTO "materials" VALUES(33,'Нейлон 40D');
INSERT INTO "materials" VALUES(34,'полиэфирное волокно');
INSERT INTO "materials" VALUES(35,'синтетический пух');
INSERT INTO "materials" VALUES(36,'полая синтетическая нить');
INSERT INTO "materials" VALUES(37,'Нейлон 30D');
INSERT INTO "materials" VALUES(38,'микроволокно');
INSERT INTO "materials" VALUES(39,'Полиэстер 210T');
INSERT INTO "materials" VALUES(40,'холлофайбер');
INSERT INTO "materials" VALUES(41,'термополиуретан');
INSERT INTO "materials" VALUES(42,'Полиэстер 75D, открытоячеистая пена');
INSERT INTO "materials" VALUES(43,'Двухслойный вспененный полиэтилен');

INSERT INTO "composition" VALUES(1,1);
INSERT INTO "composition" VALUES(1,2);
INSERT INTO "composition" VALUES(2,3);
INSERT INTO "composition" VALUES(2,4);
INSERT INTO "composition" VALUES(3,5);
INSERT INTO "composition" VALUES(3,6);
INSERT INTO "composition" VALUES(4,7);
INSERT INTO "composition" VALUES(5,8);
INSERT INTO "composition" VALUES(5,9);
INSERT INTO "composition" VALUES(6,6);
INSERT INTO "composition" VALUES(6,10);
INSERT INTO "composition" VALUES(7,11);
INSERT INTO "composition" VALUES(7,12);
INSERT INTO "composition" VALUES(8,13);
INSERT INTO "composition" VALUES(9,14);
INSERT INTO "composition" VALUES(9,15);
INSERT INTO "composition" VALUES(10,11);
INSERT INTO "composition" VALUES(10,12);
INSERT INTO "composition" VALUES(11,16);
INSERT INTO "composition" VALUES(11,17);
INSERT INTO "composition" VALUES(12,18);
INSERT INTO "composition" VALUES(12,19);
INSERT INTO "composition" VALUES(13,20);
INSERT INTO "composition" VALUES(13,21);
INSERT INTO "composition" VALUES(14,18);
INSERT INTO "composition" VALUES(14,21);
INSERT INTO "composition" VALUES(15,22);
INSERT INTO "composition" VALUES(15,23);
INSERT INTO "composition" VALUES(16,21);
INSERT INTO "composition" VALUES(16,24);
INSERT INTO "composition" VALUES(17,25);
INSERT INTO "composition" VALUES(17,26);
INSERT INTO "composition" VALUES(18,27);
INSERT INTO "composition" VALUES(18,28);
INSERT INTO "composition" VALUES(19,29);
INSERT INTO "composition" VALUES(20,30);
INSERT INTO "composition" VALUES(21,31);
INSERT INTO "composition" VALUES(21,32);
INSERT INTO "composition" VALUES(22,33);
INSERT INTO "composition" VALUES(22,34);
INSERT INTO "composition" VALUES(23,25);
INSERT INTO "composition" VALUES(23,35);
INSERT INTO "composition" VALUES(24,22);
INSERT INTO "composition" VALUES(24,36);
INSERT INTO "composition" VALUES(25,37);
INSERT INTO "composition" VALUES(25,38);
INSERT INTO "composition" VALUES(26,39);
INSERT INTO "composition" VALUES(26,40);
INSERT INTO "composition" VALUES(27,15);
INSERT INTO "composition" VALUES(28,33);
INSERT INTO "composition" VALUES(28,41);
INSERT INTO "composition" VALUES(29,42);
INSERT INTO "composition" VALUES(30,43);
INSERT INTO "composition" VALUES(31,37);
INSERT INTO "composition" VALUES(31,41);

INSERT INTO "variants" VALUES(1,'12 л');
INSERT INTO "variants" VALUES(2,'15 л');
INSERT INTO "variants" VALUES(3,'20 л');
INSERT INTO "variants" VALUES(4,'25 л');
INSERT INTO "variants" VALUES(5,'18 л');
INSERT INTO "variants" VALUES(6,'22 л');
INSERT INTO "variants" VALUES(7,'28 л');
INSERT INTO "variants" VALUES(8,'30 л');
INSERT INTO "variants" VALUES(9,'35 л');
INSERT INTO "variants" VALUES(10,'40 л');
INSERT INTO "variants" VALUES(11,'45 л');
INSERT INTO "variants" VALUES(12,'50 л');
INSERT INTO "variants" VALUES(13,'60 л');
INSERT INTO "variants" VALUES(14,'70 л');
INSERT INTO "variants" VALUES(15,'80 л');
INSERT INTO "variants" VALUES(16,'95 л');
INSERT INTO "variants" VALUES(17,'1 место');
INSERT INTO "variants" VALUES(18,'2 места');
INSERT INTO "variants" VALUES(19,'3 места');
INSERT INTO "variants" VALUES(20,'4 места');
INSERT INTO "variants" VALUES(21,'5 мест');
INSERT INTO "variants" VALUES(22,'6 мест');
INSERT INTO "variants" VALUES(23,'8 мест');
INSERT INTO "variants" VALUES(24,'10 мест');
INSERT INTO "variants" VALUES(25,'160 см');
INSERT INTO "variants" VALUES(26,'175 см');
INSERT INTO "variants" VALUES(27,'190 см');
INSERT INTO "variants" VALUES(28,'170 см');
INSERT INTO "variants" VALUES(29,'185 см');
INSERT INTO "variants" VALUES(30,'200 см');
INSERT INTO "variants" VALUES(31,'150 см');
INSERT INTO "variants" VALUES(32,'165 см');
INSERT INTO "variants" VALUES(33,'180 см');
INSERT INTO "variants" VALUES(34,'195 см');
INSERT INTO "variants" VALUES(35,'210 см');

INSERT INTO "inventory" VALUES(1,1,0);
INSERT INTO "inventory" VALUES(1,2,0);
INSERT INTO "inventory" VALUES(1,3,0);
INSERT INTO "inventory" VALUES(2,2,0);
INSERT INTO "inventory" VALUES(2,3,1);
INSERT INTO "inventory" VALUES(2,4,2);
INSERT INTO "inventory" VALUES(3,5,0);
INSERT INTO "inventory" VALUES(3,6,2);
INSERT INTO "inventory" VALUES(3,7,1);
INSERT INTO "inventory" VALUES(4,3,1);
INSERT INTO "inventory" VALUES(4,4,1);
INSERT INTO "inventory" VALUES(4,8,2);
INSERT INTO "inventory" VALUES(5,6,1);
INSERT INTO "inventory" VALUES(5,7,2);
INSERT INTO "inventory" VALUES(5,8,2);
INSERT INTO "inventory" VALUES(6,9,1);
INSERT INTO "inventory" VALUES(6,10,2);
INSERT INTO "inventory" VALUES(6,11,3);
INSERT INTO "inventory" VALUES(7,12,5);
INSERT INTO "inventory" VALUES(7,13,4);
INSERT INTO "inventory" VALUES(7,14,2);
INSERT INTO "inventory" VALUES(8,10,2);
INSERT INTO "inventory" VALUES(8,12,1);
INSERT INTO "inventory" VALUES(8,13,8);
INSERT INTO "inventory" VALUES(9,13,3);
INSERT INTO "inventory" VALUES(9,14,9);
INSERT INTO "inventory" VALUES(9,15,5);
INSERT INTO "inventory" VALUES(10,14,4);
INSERT INTO "inventory" VALUES(10,15,7);
INSERT INTO "inventory" VALUES(10,16,8);
INSERT INTO "inventory" VALUES(11,17,2);
INSERT INTO "inventory" VALUES(11,18,4);
INSERT INTO "inventory" VALUES(11,19,6);
INSERT INTO "inventory" VALUES(12,18,0);
INSERT INTO "inventory" VALUES(12,19,1);
INSERT INTO "inventory" VALUES(12,20,0);
INSERT INTO "inventory" VALUES(13,17,8);
INSERT INTO "inventory" VALUES(13,18,6);
INSERT INTO "inventory" VALUES(13,19,5);
INSERT INTO "inventory" VALUES(14,18,3);
INSERT INTO "inventory" VALUES(14,19,1);
INSERT INTO "inventory" VALUES(14,20,2);
INSERT INTO "inventory" VALUES(15,20,1);
INSERT INTO "inventory" VALUES(15,21,3);
INSERT INTO "inventory" VALUES(15,22,2);
INSERT INTO "inventory" VALUES(16,18,12);
INSERT INTO "inventory" VALUES(16,19,2);
INSERT INTO "inventory" VALUES(16,20,1);
INSERT INTO "inventory" VALUES(17,18,4);
INSERT INTO "inventory" VALUES(17,20,2);
INSERT INTO "inventory" VALUES(17,22,7);
INSERT INTO "inventory" VALUES(18,20,0);
INSERT INTO "inventory" VALUES(18,22,2);
INSERT INTO "inventory" VALUES(18,23,0);
INSERT INTO "inventory" VALUES(19,20,4);
INSERT INTO "inventory" VALUES(19,22,1);
INSERT INTO "inventory" VALUES(19,23,7);
INSERT INTO "inventory" VALUES(20,17,2);
INSERT INTO "inventory" VALUES(20,18,0);
INSERT INTO "inventory" VALUES(20,19,4);
INSERT INTO "inventory" VALUES(21,22,1);
INSERT INTO "inventory" VALUES(21,23,4);
INSERT INTO "inventory" VALUES(21,24,3);
INSERT INTO "inventory" VALUES(22,25,4);
INSERT INTO "inventory" VALUES(22,26,5);
INSERT INTO "inventory" VALUES(22,27,3);
INSERT INTO "inventory" VALUES(23,28,0);
INSERT INTO "inventory" VALUES(23,29,1);
INSERT INTO "inventory" VALUES(23,30,3);
INSERT INTO "inventory" VALUES(24,31,10);
INSERT INTO "inventory" VALUES(24,32,6);
INSERT INTO "inventory" VALUES(24,33,2);
INSERT INTO "inventory" VALUES(25,26,1);
INSERT INTO "inventory" VALUES(25,34,7);
INSERT INTO "inventory" VALUES(25,35,5);
INSERT INTO "inventory" VALUES(26,30,1);
INSERT INTO "inventory" VALUES(26,33,2);
INSERT INTO "inventory" VALUES(26,35,0);
INSERT INTO "inventory" VALUES(27,25,4);
INSERT INTO "inventory" VALUES(27,30,2);
INSERT INTO "inventory" VALUES(27,33,6);
INSERT INTO "inventory" VALUES(28,29,6);
INSERT INTO "inventory" VALUES(28,30,2);
INSERT INTO "inventory" VALUES(28,32,3);
INSERT INTO "inventory" VALUES(29,27,8);
INSERT INTO "inventory" VALUES(29,28,2);
INSERT INTO "inventory" VALUES(29,35,7);
INSERT INTO "inventory" VALUES(30,26,9);
INSERT INTO "inventory" VALUES(30,31,2);
INSERT INTO "inventory" VALUES(30,34,5);
INSERT INTO "inventory" VALUES(31,30,7);
INSERT INTO "inventory" VALUES(31,33,3);

INSERT INTO "orders" VALUES(1,7001,12,'2027-04-12');
INSERT INTO "orders" VALUES(2,7002,13,'2027-04-30');
INSERT INTO "orders" VALUES(3,7003,14,'2027-05-01');
INSERT INTO "orders" VALUES(4,7004,15,'2027-05-04');
INSERT INTO "orders" VALUES(5,7005,16,'2027-05-10');
INSERT INTO "orders" VALUES(6,7006,17,'2027-05-16');
INSERT INTO "orders" VALUES(7,7007,18,'2027-05-24');
INSERT INTO "orders" VALUES(8,7008,19,'2027-05-31');
INSERT INTO "orders" VALUES(9,7009,20,'2027-06-01');
INSERT INTO "orders" VALUES(10,7010,12,'2027-06-01');

INSERT INTO "order_lines" VALUES(1,1,1,1,1,349000);
INSERT INTO "order_lines" VALUES(1,2,11,18,2,1120000);
INSERT INTO "order_lines" VALUES(1,3,27,30,1,189000);
INSERT INTO "order_lines" VALUES(2,1,3,6,2,386000);
INSERT INTO "order_lines" VALUES(2,2,18,23,1,568000);
INSERT INTO "order_lines" VALUES(2,3,24,31,1,593000);
INSERT INTO "order_lines" VALUES(3,1,2,4,1,428000);
INSERT INTO "order_lines" VALUES(3,2,6,9,1,888000);
INSERT INTO "order_lines" VALUES(3,3,13,18,2,2249000);
INSERT INTO "order_lines" VALUES(4,1,4,3,1,512000);
INSERT INTO "order_lines" VALUES(4,2,10,15,2,1485000);
INSERT INTO "order_lines" VALUES(4,3,23,30,1,895000);
INSERT INTO "order_lines" VALUES(5,1,11,18,2,1120000);
INSERT INTO "order_lines" VALUES(5,2,14,20,1,1356000);
INSERT INTO "order_lines" VALUES(5,3,17,18,1,420000);
INSERT INTO "order_lines" VALUES(6,1,7,14,1,1249000);
INSERT INTO "order_lines" VALUES(6,2,15,20,1,2690000);
INSERT INTO "order_lines" VALUES(6,3,22,26,2,768000);
INSERT INTO "order_lines" VALUES(7,1,9,13,1,1376000);
INSERT INTO "order_lines" VALUES(7,2,19,22,2,648000);
INSERT INTO "order_lines" VALUES(7,3,28,30,1,497000);
INSERT INTO "order_lines" VALUES(8,1,6,10,2,888000);
INSERT INTO "order_lines" VALUES(8,2,21,24,1,982000);
INSERT INTO "order_lines" VALUES(8,3,25,26,1,928000);
INSERT INTO "order_lines" VALUES(9,1,5,8,1,356250);
INSERT INTO "order_lines" VALUES(9,2,12,18,1,1188000);
INSERT INTO "order_lines" VALUES(9,3,30,26,2,99000);
INSERT INTO "order_lines" VALUES(10,1,8,10,1,823500);
INSERT INTO "order_lines" VALUES(10,2,20,18,2,387750);
INSERT INTO "order_lines" VALUES(10,3,26,35,1,468000);

COMMIT;
