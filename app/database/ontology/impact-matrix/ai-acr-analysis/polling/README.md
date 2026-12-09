# Polling

This folder holds live updates and hands them back to whoever asks. One side
sends updates as it works. The other side asks once a second for what is new.

## What it knows and does not know

It knows keys, states and entries. A key is any string. A state is a flat set
of fields. Entries are a list that only grows.

It does not know what a key names or what an update means. Nothing here
imports a stage, the graph or the AI controller, so any process can use it.

It does not know where updates are kept. That is the store's business.

## Using it

    import polling

    polling.set_state(key, status="running", step="first")   # the worker
    polling.add(key, {"did": "something"})                    # the worker

    seen = polling.read(key, after=0)                         # the watcher
    seen = polling.read(key, after=seen["cursor"])            # the next beat

`read` returns the state, the entries added after the cursor, and the cursor to
pass next time. Each beat carries only what is new. A beat that is repeated or
missed does no harm, because the watcher always says how far it has got.

A key nobody has written to is not an error. `read` answers with `known` set to
false, so a watcher can start before the worker does.

## The store

| File | |
|---|---|
| `store.py` | The five things a store must do. No implementation. |
| `memory_store.py` | A store in this process's memory. The default. |
| `__init__.py` | `set_state`, `add`, `read`, `clear` and `use`. |

The memory store is enough while the worker and the watcher run in one
process. Its contents are lost when the process ends.

To keep updates somewhere else, such as Redis, write a class with the five
methods in `store.py` and call `polling.use(TheStore())` once when the program
starts. No caller changes.

Every value must be JSON. The memory store passes values through JSON so that
it behaves as a store outside the process would.

## What this is not

It is not the record of an analysis. That is the graph file. What is held here
is a live copy for watchers, and it can be thrown away.
