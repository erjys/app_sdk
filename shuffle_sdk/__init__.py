# __init__.py
# Prefer the renamed module (app_base) but fall back to shuffle_sdk for legacy.
try:
    from .app_base import AppBase, csv_parse  # type: ignore
except ImportError:
    from .shuffle_sdk import AppBase, csv_parse

__all__ = ["AppBase", "csv_parse"]
__version__ = '0.0.26'
