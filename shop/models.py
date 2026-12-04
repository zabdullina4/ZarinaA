from pathlib import Path

from django.db import models


class Category(models.Model):
    name = models.TextField()

    class Meta:
        managed = False
        db_table = 'categories'


class Section(models.Model):
    name = models.TextField()
    category = models.ForeignKey(Category, models.DO_NOTHING)

    class Meta:
        managed = False
        db_table = 'sections'


class Supplier(models.Model):
    name = models.TextField()

    class Meta:
        managed = False
        db_table = 'suppliers'


class Material(models.Model):
    name = models.TextField()

    class Meta:
        managed = False
        db_table = 'materials'


class Product(models.Model):
    sku = models.TextField()
    name = models.TextField()
    section = models.ForeignKey(Section, models.DO_NOTHING)
    supplier = models.ForeignKey(Supplier, models.DO_NOTHING)
    photo = models.TextField(null=True)
    description = models.TextField()
    price = models.PositiveIntegerField()
    materials = models.ManyToManyField(Material, through='Composition')

    class Meta:
        managed = False
        db_table = 'products'

    @property
    def image(self):
        if self.photo and Path(self.photo).name == self.photo:
            pictures = Path(__file__).resolve().parent / 'static' / 'shop' / 'Images'
            if (pictures / self.photo).is_file():
                return f'shop/Images/{self.photo}'
        return 'shop/picture.png'


class Composition(models.Model):
    pk = models.CompositePrimaryKey('product_id', 'material_id')
    product = models.ForeignKey(Product, models.DO_NOTHING)
    material = models.ForeignKey(Material, models.DO_NOTHING)

    class Meta:
        managed = False
        db_table = 'composition'


class Inventory(models.Model):
    pk = models.CompositePrimaryKey('product_id', 'variant_id')
    product = models.ForeignKey(Product, models.DO_NOTHING, related_name='inventory')
    variant_id = models.IntegerField()
    quantity = models.PositiveIntegerField()

    class Meta:
        managed = False
        db_table = 'inventory'


class Order(models.Model):
    placed_on = models.DateField()

    class Meta:
        managed = False
        db_table = 'orders'


class OrderLine(models.Model):
    pk = models.CompositePrimaryKey('order_id', 'line_number')
    order = models.ForeignKey(Order, models.DO_NOTHING)
    line_number = models.PositiveIntegerField()
    product = models.ForeignKey(Product, models.DO_NOTHING)

    class Meta:
        managed = False
        db_table = 'order_lines'
