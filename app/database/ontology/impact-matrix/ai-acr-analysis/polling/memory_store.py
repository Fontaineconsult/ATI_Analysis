"""A store that lives in this process's memory.

It is the default. It is enough while the code that sends updates and the code
that reads them run in the same process. Everything in it is lost when the
process ends.

Values are passed through JSON on the way in and on the way out. A caller
cannot change what is stored by changing a dict it holds, and a value that is
not JSON fails here as it would in a store outside the process.
"""
import json
import threading

from .store import Store


class MemoryStore(Store):
    def __init__(self):
        self._lock = threading.Lock()
        self._states = {}
        self._entries = {}

    def merge_state(self, key, fields):
        fields = json.loads(json.dumps(fields))
        with self._lock:
            self._states.setdefault(key, {}).update(fields)

    def append(self, key, entry):
        text = json.dumps(entry)
        with self._lock:
            held = self._entries.setdefault(key, [])
            held.append(text)
            return len(held)

    def state(self, key):
        with self._lock:
            if key not in self._states and key not in self._entries:
                return None
            return json.loads(json.dumps(self._states.get(key, {})))

    def entries(self, key, after=0):
        with self._lock:
            held = list(self._entries.get(key, [])[after:])
        return [json.loads(text) for text in held]

    def delete(self, key):
        with self._lock:
            self._states.pop(key, None)
            self._entries.pop(key, None)
