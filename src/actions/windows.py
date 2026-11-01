import asyncio
import sys

from ..niri import niri_conn
from .registry import action_handler


@action_handler("close-window")
async def handle_close_window(data, writer):
    """Closes the currently focused window."""
    await niri_conn.send({"Action": {"CloseWindow": {"id": None}}})


@action_handler("maximize-column")
async def handle_maximize_column(data, writer):
    """Maximizes the currently focused column."""
    await niri_conn.send({"Action": {"MaximizeColumn": {}}})


@action_handler("toggle-fullscreen")
async def handle_toggle_fullscreen(data, writer):
    """Toggles fullscreen mode for the currently focused window."""
    await niri_conn.send({"Action": {"FullscreenWindow": {"id": None}}})


@action_handler("focus-workspace")
async def handle_focus_workspace(data, writer):
    """Focuses a workspace by its index."""
    index = data.get("index")
    if index is not None:
        await niri_conn.send(
            {"Action": {"FocusWorkspace": {"reference": {"Index": int(index)}}}}
        )


@action_handler("focus-workspace-up")
async def handle_focus_workspace_up(data, writer):
    """Focuses the workspace above."""
    await niri_conn.send({"Action": {"FocusWorkspaceUp": {}}})


@action_handler("focus-workspace-down")
async def handle_focus_workspace_down(data, writer):
    """Focuses the workspace below."""
    await niri_conn.send({"Action": {"FocusWorkspaceDown": {}}})


@action_handler("focus-window")
async def handle_focus_window(data, writer):
    """Focuses a window by its ID."""
    win_id = data.get("id")
    if win_id is not None:
        await niri_conn.send({"Action": {"FocusWindow": {"id": int(win_id)}}})


@action_handler("close-window-by-id")
async def handle_close_window_by_id(data, writer):
    """Closes a specific window by its ID."""
    win_id = data.get("id")
    if win_id is not None:
        await niri_conn.send({"Action": {"CloseWindow": {"id": int(win_id)}}})


_wtype_process = None
_niri_listener_task = None


async def _niri_window_focus_listener():
    global _wtype_process, _niri_listener_task
    try:
        async for event in niri_conn.stream_events():
            if "WindowFocusChanged" in event:
                if _wtype_process and _wtype_process.returncode is None:
                    _wtype_process.terminate()
                    try:
                        await _wtype_process.wait()
                    except ProcessLookupError:
                        pass
                _wtype_process = None
                break
    except asyncio.CancelledError:
        pass
    finally:
        _niri_listener_task = None


@action_handler("toggle_super")
async def toggle_super(data, writer):
    """Toggles the SUPER key state using wtype and listens for Niri focus changes."""
    global _wtype_process, _niri_listener_task

    if _wtype_process and _wtype_process.returncode is None:
        # If running, kill it to release the key
        _wtype_process.terminate()
        try:
            await _wtype_process.wait()
        except ProcessLookupError:
            pass
        _wtype_process = None

        if _niri_listener_task and not _niri_listener_task.done():
            _niri_listener_task.cancel()
        _niri_listener_task = None
        print("SUPER key released (wtype killed).", file=sys.stderr)
    else:
        # If not running, start wtype to hold the key
        try:
            _wtype_process = await asyncio.create_subprocess_exec(
                "wtype", "-M", "logo", "-s", "100000", "-m", "logo"
            )
            print("SUPER key pressed via wtype.", file=sys.stderr)

            # Start listener to kill wtype on focus change
            if _niri_listener_task and not _niri_listener_task.done():
                _niri_listener_task.cancel()
            _niri_listener_task = asyncio.create_task(_niri_window_focus_listener())
        except Exception as e:
            print(f"Error starting wtype: {e}", file=sys.stderr)
