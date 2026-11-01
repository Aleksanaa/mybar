#!/usr/bin/env python

import asyncio
import json
import sys
import threading

from src.actions import ACTION_HANDLERS
from src.monitors.workers import THREAD_WORKERS
from src.tasks import LONG_RUNNING_TASKS
from src.utils import write_json


async def read_stdin(reader, writer):
    """Reads and processes JSON lines from a stream reader."""
    while not reader.at_eof():
        line = await reader.readline()
        if not line:
            continue

        try:
            data = json.loads(line)
        except json.JSONDecodeError:
            continue

        action = data.get("action")
        if action in ACTION_HANDLERS:
            # Schedule the handler to run without blocking the main loop
            asyncio.create_task(ACTION_HANDLERS[action](data, writer))
        else:
            error_response = {
                "status": "error",
                "message": f"Unknown action: '{action}'",
            }
            await write_json(writer, error_response)


async def main():
    """Main function to set up streams and run tasks."""
    loop = asyncio.get_running_loop()

    # Create stream reader and writer for stdin/stdout
    reader = asyncio.StreamReader()
    await loop.connect_read_pipe(
        lambda: asyncio.StreamReaderProtocol(reader), sys.stdin
    )

    writer_transport, writer_protocol = await loop.connect_write_pipe(
        asyncio.streams.FlowControlMixin, sys.stdout
    )
    writer = asyncio.StreamWriter(writer_transport, writer_protocol, reader, loop)

    for worker in THREAD_WORKERS:
        threading.Thread(target=worker, args=(loop, writer), daemon=True).start()

    # Start long-running tasks from the registry
    background_tasks = [
        asyncio.create_task(task(writer)) for task in LONG_RUNNING_TASKS
    ]

    # Start the stdin reader task
    stdin_task = asyncio.create_task(read_stdin(reader, writer))

    # Run until the stdin reader is complete
    await stdin_task

    # Cleanly shut down the long-running tasks
    for task in background_tasks:
        task.cancel()
    await asyncio.gather(*background_tasks, return_exceptions=True)

    writer.close()
    await writer.wait_closed()


if __name__ == "__main__":
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        print("\nExiting.", file=sys.stderr)
