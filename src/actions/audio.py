import asyncio
import sys

from pulsectl_asyncio import PulseAsync

from .registry import action_handler

pulse_setter = None


@action_handler("set_volume")
async def set_volume(data, writer):
    """Sets the system volume."""
    global pulse_setter
    percent = data.get("value")
    if percent is None:
        print("Error: Missing 'value' field in set_volume", file=sys.stderr)
        return

    # Ensure percent is between 0 and 1
    percent = max(0.0, min(1.0, float(percent)))

    try:
        if pulse_setter is None:
            pulse_setter = PulseAsync("volume-setter")
            await pulse_setter.connect()

        server_info = await pulse_setter.server_info()
        default_sink_name = server_info.default_sink_name
        sinks = await pulse_setter.sink_list()
        for sink in sinks:
            if sink.name == default_sink_name:
                await pulse_setter.volume_set_all_chans(sink, percent)
                break
    except Exception as e:
        print(f"Error setting volume: {e}", file=sys.stderr)
        pulse_setter = None


@action_handler("toggle_mute")
async def toggle_mute(data, writer):
    """Toggles the mute state of the default audio sink."""
    global pulse_setter
    try:
        if pulse_setter is None:
            pulse_setter = PulseAsync("volume-setter")
            await pulse_setter.connect()

        server_info = await pulse_setter.server_info()
        default_sink_name = server_info.default_sink_name
        sinks = await pulse_setter.sink_list()
        for sink in sinks:
            if sink.name == default_sink_name:
                await pulse_setter.mute(sink, not sink.mute)
                break
    except Exception as e:
        print(f"Error toggling mute: {e}", file=sys.stderr)
        pulse_setter = None


@action_handler("set_sink")
async def set_sink(data, writer):
    """Sets the default audio sink."""
    global pulse_setter
    sink_id = data.get("sink_id")
    if not sink_id:
        print("Error: Missing 'sink_id' field in set_sink", file=sys.stderr)
        return

    try:
        if pulse_setter is None:
            pulse_setter = PulseAsync("volume-setter")
            await pulse_setter.connect()

        sinks = await pulse_setter.sink_list()
        for sink in sinks:
            if sink.name == sink_id:
                await pulse_setter.default_set(sink)
                break
    except Exception as e:
        print(f"Error setting sink: {e}", file=sys.stderr)
        pulse_setter = None
