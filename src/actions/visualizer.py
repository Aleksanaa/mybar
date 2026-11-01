from ..monitors.audio_visualizer import VISUALIZER_ENABLED_EVENT
from .registry import action_handler


@action_handler("toggle_visualizer")
async def toggle_visualizer(data, writer):
    """Toggles the audio visualizer enabled state."""
    enabled = data.get("enabled", False)
    if enabled:
        VISUALIZER_ENABLED_EVENT.set()
    else:
        VISUALIZER_ENABLED_EVENT.clear()
