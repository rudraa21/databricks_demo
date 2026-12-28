"""Pure-Python helpers shared by the Day 5 job notebooks.

Kept free of Spark so they can be unit-tested with plain pytest (see tests/).
"""
import json

KNOWN_REGIONS = ("NORTH", "SOUTH", "WEST", "EAST")


def normalize_region(region):
    """Trim and upper-case a region; blank or None becomes None."""
    if region is None:
        return None
    cleaned = str(region).strip().upper()
    return cleaned or None


def is_known_region(region):
    """True when the (normalized) region is one of KNOWN_REGIONS."""
    return normalize_region(region) in KNOWN_REGIONS


def line_amount(qty, price):
    """qty * price rounded to 2 decimals; negative values are rejected."""
    if qty is None or price is None:
        return 0.0
    if qty < 0 or price < 0:
        raise ValueError(f"qty and price must be >= 0 (got qty={qty}, price={price})")
    return round(qty * price, 2)


def parse_regions(value):
    """Parse a JSON list of regions (the job's `regions` parameter), normalized and de-duplicated."""
    regions = json.loads(value) if isinstance(value, str) else list(value)
    if not isinstance(regions, list) or not regions:
        raise ValueError("regions must be a non-empty JSON list")
    out = []
    for r in regions:
        n = normalize_region(r)
        if n and n not in out:
            out.append(n)
    return out
