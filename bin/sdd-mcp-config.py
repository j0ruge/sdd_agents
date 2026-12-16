#!/usr/bin/env python3
"""Select the STDIO MCP definitions authorized by the operator."""

import json
import os
from pathlib import Path
import re
import sys


NAME = re.compile(r"[A-Za-z0-9_-]+", re.ASCII)


def unique_object(pairs):
    result = dict(pairs)
    if len(result) != len(pairs):
        raise ValueError("the MCP catalog contains a duplicate key")
    return result


def stdio_definition(entry):
    if not isinstance(entry, dict) or entry.keys() - {"type", "command", "args"}:
        raise ValueError("a declared MCP server needs an STDIO command and optional arguments")
    if entry.get("type", "stdio") != "stdio":
        raise ValueError("only STDIO MCP servers can be declared")
    command = entry.get("command")
    args = entry.get("args", [])
    if not isinstance(command, str) or "\0" in command or not Path(command).is_absolute():
        raise ValueError("an authorized MCP command must be an absolute executable path")
    if not Path(command).is_file() or not os.access(command, os.X_OK):
        raise ValueError("an authorized MCP command is not executable")
    if not isinstance(args, list) or any(not isinstance(arg, str) or "\0" in arg for arg in args):
        raise ValueError("authorized MCP arguments must be a list of strings")
    return {"command": command, "args": args}


def selection(repo, catalog, declaration):
    names = [name.strip() for name in declaration.split(",")]
    if any(not NAME.fullmatch(name) for name in names) or len(set(names)) != len(names):
        raise ValueError("the hat must name distinct MCP servers using letters, digits, underscores or dashes")
    file = Path(catalog)
    if not file.is_absolute():
        raise ValueError("SDD_MCP_CONFIG must name an absolute operator catalog outside the target checkout")
    file = file.resolve(strict=True)
    if not file.is_file() or file.is_relative_to(Path(repo).resolve()):
        raise ValueError("SDD_MCP_CONFIG must name a regular file outside the target checkout")
    try:
        catalog = json.loads(file.read_text(encoding="utf-8"), object_pairs_hook=unique_object)
    except json.JSONDecodeError:
        raise ValueError("the MCP catalog is not valid JSON") from None
    servers = catalog.get("mcpServers") if isinstance(catalog, dict) else None
    if not isinstance(servers, dict):
        raise ValueError("the operator MCP catalog needs an mcpServers object")
    if any(name not in servers for name in names):
        raise ValueError("the operator catalog does not authorize every MCP server declared by the hat")
    return {"mcpServers": {name: stdio_definition(servers[name]) for name in names}}


def main():
    if len(sys.argv) != 4:
        print("usage: sdd-mcp-config.py <checkout> <catalog> <declaration>", file=sys.stderr)
        return 2
    try:
        projected = json.dumps(selection(*sys.argv[1:]), ensure_ascii=False)
        projected.encode("utf-8")
    except (OSError, UnicodeError, RuntimeError):
        print("MCP authorization: the operator catalog or an executable could not be read", file=sys.stderr)
        return 1
    except ValueError as error:
        print(f"MCP authorization: {error}", file=sys.stderr)
        return 1
    print(projected)
    return 0


if __name__ == "__main__":
    sys.exit(main())
