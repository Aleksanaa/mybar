"""Action handlers, grouped by the subsystem they control."""

from .registry import ACTION_HANDLERS
from . import (  # noqa: F401
    audio,
    brightness,
    media,
    notifications,
    power,
    visualizer,
    windows,
)

__all__ = ["ACTION_HANDLERS"]
