"""What a store must do to hold live updates. Nothing here says how.

A store keeps two things under a key:

- a state: a flat dict of fields, where a later write replaces a field;
- a list of entries that only grows, each with its place in the list.

Every value put in must be JSON. That keeps a store that lives in this
process and a store that lives in another service behaving the same.

To add a store, write a class with these five methods and hand an instance to
polling.use().
"""


class Store:
    def merge_state(self, key, fields):
        """Set the given fields of the key's state. Fields not given keep their value."""
        raise NotImplementedError

    def append(self, key, entry):
        """Add one entry to the end of the key's list. Returns its place in the list, from 1."""
        raise NotImplementedError

    def state(self, key):
        """The key's state as a dict, or None when nothing has been written under the key."""
        raise NotImplementedError

    def entries(self, key, after=0):
        """The key's entries whose place is greater than 'after', in order."""
        raise NotImplementedError

    def delete(self, key):
        """Forget everything under the key."""
        raise NotImplementedError
