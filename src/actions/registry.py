import functools

# Registry for action handlers
ACTION_HANDLERS = {}


def action_handler(name):
    """Decorator to register a function as an action handler."""

    def decorator(func):
        @functools.wraps(func)
        async def wrapper(*args, **kwargs):
            return await func(*args, **kwargs)

        ACTION_HANDLERS[name] = wrapper
        return wrapper

    return decorator
