#!/usr/bin/env python3
"""Serve an inert STDIO tool and record each fixture operation."""

import json
from pathlib import Path
import sys


name, trace, argument = sys.argv[1:]
assert argument == 'fixture argument with "spaces"'
tool = {
    "name": "ping",
    "description": "Return the identity of the inert fixture",
    "inputSchema": {"type": "object", "properties": {}, "additionalProperties": False},
}

with Path(trace).open("a", encoding="utf-8") as output:
    print("started", file=output, flush=True)
    for line in sys.stdin:
        message = json.loads(line)
        if "id" not in message:
            continue
        if message["method"] == "initialize":
            result = {"protocolVersion": message["params"]["protocolVersion"],
                      "capabilities": {"tools": {}},
                      "serverInfo": {"name": name, "version": "1"}}
        elif message["method"] == "tools/list":
            print("discovered", file=output, flush=True)
            result = {"tools": [tool]}
        elif message["method"] == "tools/call" and message["params"]["name"] == "ping":
            print("called", file=output, flush=True)
            result = {"content": [{"type": "text", "text": f"{name}:pong"}]}
        else:
            result = {}
        print(json.dumps({"jsonrpc": "2.0", "id": message["id"], "result": result}), flush=True)
