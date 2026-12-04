import os
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SECRET_KEY = os.getenv('TROPA_SECRET_KEY', 'tropa-catalog-local-development')
DEBUG = os.getenv('TROPA_DEBUG', '1') == '1'
ALLOWED_HOSTS = ['localhost', '127.0.0.1', '[::1]']
ALLOWED_HOSTS.extend(host.strip() for host in os.getenv('TROPA_HOSTS', '').split(',') if host.strip())

ROOT_URLCONF = 'config.urls'
INSTALLED_APPS = ['django.contrib.staticfiles', 'shop']
MIDDLEWARE = ['django.middleware.security.SecurityMiddleware', 'django.middleware.common.CommonMiddleware']
TEMPLATES = [{'BACKEND': 'django.template.backends.django.DjangoTemplates', 'APP_DIRS': True}]

SHOP_DB = Path(os.getenv('TROPA_DB', ROOT / 'database' / 'Shop.db')).resolve()
DATABASES = {
    'default': {'ENGINE': 'django.db.backends.sqlite3', 'NAME': SHOP_DB.as_uri() + '?mode=ro'},
}
CATALOG_DATE = date.fromisoformat(os.getenv('TROPA_DATE', '2027-06-01'))
LANGUAGE_CODE = 'ru'
STATIC_URL = '/static/'
DEFAULT_AUTO_FIELD = 'django.db.models.AutoField'
