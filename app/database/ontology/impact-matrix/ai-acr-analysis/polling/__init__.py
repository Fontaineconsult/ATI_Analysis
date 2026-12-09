"""Live updates: one side sends them, the other side reads what is new.

    import polling

    # the side doing the work
    polling.set_state("some-key", status="running", step="first")
    polling.add("some-key", {"did": "something"})

    # the side watching, once a second
    seen = polling.read("some-key", after=0)
    seen = polling.read("some-key", after=seen["cursor"])

A key is any string. The code here knows nothing about what the key names or
what the updates mean. It also does not know where the updates are kept: that
is the store's business. The default store is this process's memory, and
polling.use() swaps in another.

read() answers with:

    {"key": ..., "known": True or False,
     "state": {...the latest fields..., "updated_at": ...},
     "entries": [...only the entries after the cursor...],
     "cursor": the number to pass as 'after' next time}

Each entry comes back with its 'sequence' (its place, from 1) and 'at' (when it
was added). An unknown key is not an error: 'known' is False and the rest is
empty, so a watcher can start before the worker does.
"""
from datetime import datetime, timezone

from .memory_store import MemoryStore
from .store import Store

__all__ = ["set_state", "add", "read", "clear", "use", "Store", "MemoryStore"]

_store = MemoryStore()


def use(store):
    """Keep updates in the given store from now on. Call it once, when the program starts."""
    global _store
    _store = store


def _now():
    return datetime.now(timezone.utc).isoformat()


def set_state(key, **fields):
    """Set fields of the key's state. Fields not named keep their value."""
    _store.merge_state(key, {**fields, "updated_at": _now()})


def add(key, entry):
    """Add one entry to the key's list. Returns its sequence number, from 1."""
    return _store.append(key, {**entry, "at": _now()})


def read(key, after=0):
    """The key's state and the entries added after the cursor."""
    state = _store.state(key)
    if state is None:
        return {"key": key, "known": False, "state": {}, "entries": [], "cursor": after}
    new = [{**entry, "sequence": after + n} for n, entry in enumerate(_store.entries(key, after), start=1)]
    return {"key": key, "known": True, "state": state, "entries": new, "cursor": after + len(new)}


def clear(key):
    """Forget the key's state and entries."""
    _store.delete(key)
