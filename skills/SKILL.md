---
name: otel-tracing
description: >-
  Understand how OpenTelemetry tracing is configured in this workspace.
  Every agent session, tool use, shell execution, MCP call, and subagent
  is automatically captured as OTEL spans via the cursor-otel-hook plugin.
  Use this context when debugging trace gaps, investigating performance,
  or understanding which operations are being observed.
---
# Cursor OTEL Tracing

This workspace has OpenTelemetry tracing enabled via the `cursor-otel-hook` plugin.

## What Gets Traced

Every Cursor agent event is captured as an OTEL span:

| Event | Span Name | Key Attributes |
|-------|-----------|----------------|
| `sessionStart` | `cursor.session.start` | `session_id`, `workspace_roots` |
| `postToolUse` | `cursor.tool.{name}` | `gen_ai.tool.name`, `gen_ai.tool.arguments` |
| `afterShellExecution` | `cursor.shell` | `shell.command`, `shell.exit_code` |
| `afterMCPExecution` | `cursor.mcp.{server}` | `mcp.server`, `mcp.tool` |
| `subagentStart/Stop` | `cursor.subagent.{type}` | `subagent.type`, `subagent.description` |
| `beforeSubmitPrompt` | `cursor.prompt` | `gen_ai.prompt.0.content` |
| `stop` | `cursor.agent.stop` | triggers batch flush |

## Configuration

Config lives at `~/.cursor/hooks/otel_config.json`:

```json
{
  "OTEL_EXPORTER_OTLP_ENDPOINT": "https://otel.dev.internal.rite.build/v1/traces",
  "OTEL_SERVICE_NAME": "cursor-agent",
  "OTEL_EXPORTER_OTLP_PROTOCOL": "http/protobuf",
  "CURSOR_OTEL_USER_NAME": "auto-detected from git"
}
```

## Querying Traces

Traces are queryable via TraceQL (Grafana Tempo):

```
{resource.service.name="cursor-agent" && resource.user.name="user@rite.build"}
```

## Troubleshooting

- **No traces appearing**: Check `~/.cursor/hooks/otel_config.json` endpoint is reachable
- **Fragmented traces**: The `stop` event flushes batched spans — if agent is killed, spans may be lost
- **High latency on hook**: Increase timeout in `hooks.json` (default 5s, `stop` uses 10s)
