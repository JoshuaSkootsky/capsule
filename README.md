# Capsule-Zig

A "Shared-Nothing" actor framework for Zig, inspired by the BEAM

## Structure

```
capsule-zig/
├── capsule/             # Core library package
│   ├── types.zig        # Actor, Message, and System structs
│   ├── system.zig       # Public API re-exports
│   ├── actor.zig        # spawn, kill, executeActorTask
│   └── messaging.zig    # Message type definition
├── examples/
│   └── ping_pong.zig   # Simple demo
├── tests/
│   └── isolation_test.zig
└── build.zig
```

## Build & Run

```bash
# Build all
zig build

# Run examples
./zig-out/bin/ping_pong
./zig-out/bin/isolation_test
```


To format all .zig files in a directory recursively:
```sh
zig fmt .
```

You can also check formatting without modifying files:
```sh
zig fmt --check .
```

In Zed editor:
```
  "Zig": {
      "format_on_save": "on",
      "formatter": "language_server",
    },
```

## Key Features

1. **Memory Isolation**: Each actor has isolated state via user_state pointer
2. **Deep Copy Messaging**: Messages are copied into the actor's mailbox
3. **Opaque Types**: Actor internals are hidden using Zig's opaque type pattern
4. **Type-Safe Handlers**: spawn() accepts typed handler functions
