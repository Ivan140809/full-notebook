CREATE TABLE outbox_events (
   seq INTEGER PRIMARY KEY AUTOINCREMENT,
   id TEXT NOT NULL UNIQUE,
   kind TEXT NOT NULL,
   entity_id TEXT NOT NULL,
   payload TEXT NOT NULL,
   occurred_at TEXT NOT NULL,
   sent_at TEXT
);

CREATE INDEX outbox_pending ON outbox_events (seq) WHERE sent_at IS NULL;
