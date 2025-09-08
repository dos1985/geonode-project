# -*- coding: utf-8 -*-

__version__ = (4, 2, 0, "dev", 0)

# В Django 3.2+ это не обязательно, но можно оставить
default_app_config = "project_name.apps.AppConfig"

def get_version():
    from . import version
    return version.get_version(__version__)
