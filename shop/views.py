import logging
from datetime import timedelta

from django.conf import settings
from django.db import DatabaseError
from django.db.models import Exists, OuterRef, Prefetch, Sum
from django.shortcuts import render
from django.views.decorators.http import require_safe

from .models import Material, OrderLine, Product

logger = logging.getLogger(__name__)


def rubles(cents):
    whole, part = divmod(cents, 100)
    grouped = f'{whole:,}'.replace(',', '\N{NO-BREAK SPACE}')
    return f'{grouped},{part:02d}\N{NO-BREAK SPACE}₽'


def catalog_rows(reference_date):
    month_start = reference_date.replace(day=1)
    previous_start = (month_start - timedelta(days=1)).replace(day=1)
    recent_lines = OrderLine.objects.filter(
        product_id=OuterRef('pk'),
        order__placed_on__gte=previous_start,
        order__placed_on__lt=month_start,
    )
    query = (
        Product.objects.select_related('section__category', 'supplier')
        .prefetch_related(Prefetch('materials', queryset=Material.objects.order_by('id')))
        .annotate(in_stock=Sum('inventory__quantity', default=0), ordered_last_month=Exists(recent_lines))
        .order_by('sku')
    )
    rows = []
    for product in query:
        discounted = not product.ordered_last_month
        price_cents = (product.price * 3 + 2) // 4 if discounted else product.price
        rows.append({
            'product': product,
            'materials': ', '.join(material.name for material in product.materials.all()),
            'price': rubles(price_cents),
            'old_price': rubles(product.price) if discounted else '',
            'availability': 'много' if product.in_stock > 5 else 'мало',
            'low_stock': product.in_stock <= 3,
        })
    return rows


@require_safe
def catalog(request):
    try:
        products = catalog_rows(settings.CATALOG_DATE)
    except DatabaseError:
        logger.exception('Не удалось прочитать каталог «Тропы»')
        return render(request, 'shop/index.html', {'database_error': True}, status=503)
    return render(request, 'shop/index.html', {
        'rows': products,
        'reference_date': settings.CATALOG_DATE,
    })
