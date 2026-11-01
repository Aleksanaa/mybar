import asyncio

from ..monitors.notification_monitor import get_notification_service
from .registry import action_handler


@action_handler("clear-notifications")
async def clear_notifications(data, writer):
    """Clears all notifications."""
    service = get_notification_service()
    if service:
        await asyncio.to_thread(service.clear_all)


@action_handler("toggle-dnd")
async def toggle_dnd(data, writer):
    """Toggles Do Not Disturb mode."""
    service = get_notification_service()
    if service:
        await asyncio.to_thread(service.set_dnd, not service.dnd)


@action_handler("close-notification")
async def close_notification(data, writer):
    """Closes a specific notification by its ID."""
    notification_id = data.get("id")
    service = get_notification_service()
    if service and notification_id is not None:
        await asyncio.to_thread(service.user_close_notification, int(notification_id))


@action_handler("clear-app-notifications")
async def clear_app_notifications(data, writer):
    """Clears all notifications for a specific app."""
    app_name = data.get("app_name")
    service = get_notification_service()
    if service and app_name:
        await asyncio.to_thread(service.clear_app_notifications, app_name)


@action_handler("invoke-notification-action")
async def invoke_notification_action(data, writer):
    """Invokes a notification action."""
    notification_id = data.get("id")
    action_key = data.get("action_key")
    service = get_notification_service()
    if service and notification_id is not None and action_key:
        await asyncio.to_thread(
            service.ActionInvoked, int(notification_id), str(action_key)
        )
