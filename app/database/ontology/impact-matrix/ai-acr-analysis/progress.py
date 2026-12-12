"""What a stage publishes about its work while it runs.

    import progress

    progress.call(graph_hash, "01_extract", 12, "record_reported_result", values, said)

A stage calls a function here at each point worth reporting. The function
builds one entry and adds it to the poller under the graph's hash, where
stage_controller.status() returns it with the run's state.

This file is the one place that decides what an entry holds. The stages pass
what they have and know nothing of the entry's shape.

THE SHAPE IS NOT DECIDED. The entries go out through the web API, so their
fields should be what the front end needs. Until that is settled, each
function below publishes a small placeholder. Change the dict a function
builds and nothing else needs to change.

Rules that hold whatever the shape:

- An entry is small and is JSON. The poller copies every value through JSON.
- An entry is a fact about one moment and is never changed afterwards. A
  figure that changes, such as rows recorded so far, belongs in the state,
  through polling.set_state.
- Nothing here reads the graph file. Only the thread running the stage can
  read it during a run, so a figure from the graph is read by the stage and
  passed in.
"""
import polling


def call(graph_hash, stage, sequence, function, values, said):
    """One write function the model called, and the sentence it answered with."""
    # Placeholder shape. 'values' is left out until the front end's needs are known.
    return polling.add(graph_hash, {"kind": "call", "stage": stage, "sequence": sequence, "function": function, "said": said})
