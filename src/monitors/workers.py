"""Thread workers and long-running monitors started by the application."""

# Importing these modules registers their @long_running_task functions.
# Keep this order: tasks start in registration order.
from . import (  # noqa: F401,I001
    audio_visualizer,
    net_monitor,
    system_monitor,
    niri_monitor,
)
from .brightness_monitor import brightness_thread_worker
from .mpris_monitor import mpris_thread_worker
from .notification_monitor import notification_thread_worker
from .power_profile_monitor import power_profiles_dbus_worker
from .swayidle_monitor import swayidle_dbus_worker
from .upower_monitor import upower_dbus_worker
from .volume_monitor import volume_thread_worker

THREAD_WORKERS = [
    power_profiles_dbus_worker,
    swayidle_dbus_worker,
    upower_dbus_worker,
    brightness_thread_worker,
    volume_thread_worker,
    mpris_thread_worker,
    notification_thread_worker,
]
