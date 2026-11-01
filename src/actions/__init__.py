"""Action handlers, grouped by the subsystem they control."""

from . import (  # noqa: F401
    audio,
    brightness,
    media,
    notifications,
    power,
    visualizer,
    windows,
)
from .registry import ACTION_HANDLERS

__all__ = ["ACTION_HANDLERS"]
