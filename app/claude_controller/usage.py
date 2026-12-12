"""Token counts and what a call cost.

One ``Usage`` object serves a single request and a tool-runner loop. ``add``
folds in another turn's counts, so a loop reports its cumulative spend instead of
only the last turn's.

Rates are US dollars per million tokens, read on 2026-12-01. They are a local copy
for reporting, not a billing record, and the published pricing page is the source.
"""
from dataclasses import dataclass

# model -> (input, output, cache read). A cache write costs 1.25x input at the
# default 5 minute TTL and 2x input at the 1 hour TTL.
PRICES = {
    "claude-opus-5-5": (4.00, 20.00, 0.20),
    "claude-sonnet-5-5": (2.00, 10.00, 0.10),
    # Haiku 5.5 rates hold for prompts up to 100K tokens. Its cache read rate is
    # not published here, so the generic tenth-of-input ratio stands in.
    "claude-haiku-5-5": (0.10, 0.50, 0.01),
}

CACHE_WRITE_MULTIPLIER = {"5m": 1.25, "1h": 2.0}


@dataclass
class Usage:
    """Token counts for one call, or for every turn of one loop."""

    model: str
    input_tokens: int = 0
    output_tokens: int = 0
    cache_creation_input_tokens: int = 0
    cache_read_input_tokens: int = 0
    turns: int = 0
    cache_ttl: str = "5m"

    @classmethod
    def of(cls, model, raw, cache_ttl="5m"):
        usage = cls(model=model, cache_ttl=cache_ttl)
        usage.add(raw)
        return usage

    def add(self, raw):
        """Fold in one turn's SDK usage object. Absent counters read as zero."""
        self.input_tokens += getattr(raw, "input_tokens", 0) or 0
        self.output_tokens += getattr(raw, "output_tokens", 0) or 0
        self.cache_creation_input_tokens += getattr(raw, "cache_creation_input_tokens", 0) or 0
        self.cache_read_input_tokens += getattr(raw, "cache_read_input_tokens", 0) or 0
        self.turns += 1
        return self

    @property
    def cost_usd(self):
        """What these counts cost, rounded to the cent-fraction worth printing.

        An unpriced model returns 0.0, which reads as "not tracked" rather than
        "free", so check the model is in PRICES before reporting a figure.
        """
        rates = PRICES.get(self.model)
        if rates is None:
            return 0.0
        rate_in, rate_out, rate_cache_read = rates
        write_multiplier = CACHE_WRITE_MULTIPLIER.get(self.cache_ttl, 1.25)
        total = (
            self.input_tokens * rate_in
            + self.cache_creation_input_tokens * rate_in * write_multiplier
            + self.cache_read_input_tokens * rate_cache_read
            + self.output_tokens * rate_out
        )
        return round(total / 1e6, 6)

    def counts(self):
        """The four token counts alone."""
        return {
            "input_tokens": self.input_tokens,
            "output_tokens": self.output_tokens,
            "cache_creation_input_tokens": self.cache_creation_input_tokens,
            "cache_read_input_tokens": self.cache_read_input_tokens,
        }

    def as_dict(self):
        return {"model": self.model, "turns": self.turns, **self.counts(), "cost_usd": self.cost_usd}
