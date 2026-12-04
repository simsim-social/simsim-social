"""Transparent starter ranking model for SIMSIM's For You feed.
Not a trained AI model: weights should be calibrated using real, consented product analytics.
"""
from dataclasses import dataclass
from math import log1p
from datetime import datetime, timezone

@dataclass
class Signals:
    watch_seconds: float = 0
    duration_seconds: float = 1
    completed: bool = False
    rewatches: int = 0
    liked: bool = False
    commented: bool = False
    shared: bool = False
    saved: bool = False
    followed_creator: bool = False
    topic_affinity: float = 0.0  # normalized 0..1
    report_count: int = 0

def simsim_score(s: Signals, created_at: datetime, now=None) -> float:
    now = now or datetime.now(timezone.utc)
    duration = max(s.duration_seconds, 1)
    retention = min(max(s.watch_seconds / duration, 0), 1.5)
    age_hours = max((now - created_at).total_seconds() / 3600, 0)
    freshness = 1 / (1 + age_hours / 36)
    score = (
        0.30 * retention
        + 0.12 * float(s.completed)
        + 0.07 * log1p(max(s.rewatches, 0))
        + 0.12 * float(s.liked)
        + 0.08 * float(s.commented)
        + 0.10 * float(s.shared)
        + 0.06 * float(s.saved)
        + 0.08 * float(s.followed_creator)
        + 0.12 * min(max(s.topic_affinity, 0), 1)
        + 0.05 * freshness
    )
    # Safety down-ranking; reports must still be reviewed and not treated as proof.
    score -= min(max(s.report_count, 0), 5) * 0.08
    return round(score, 4)

def rank_candidates(candidates):
    """Each candidate: {'signals': Signals, 'created_at': datetime, ...}."""
    return sorted(candidates,
                  key=lambda c: simsim_score(c['signals'], c['created_at']),
                  reverse=True)
