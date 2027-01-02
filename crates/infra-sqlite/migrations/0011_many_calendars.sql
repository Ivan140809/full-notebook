
CREATE TABLE calendars (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    color TEXT NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

INSERT INTO calendars
SELECT '0190f0a0-0000-7000-8000-00000000ca1e', 'Mi calendario', '#3366ff', '2027-01-01T00:00:00Z', '2027-01-01T00:00:00Z'
WHERE EXISTS (SELECT 1 FROM milestones) OR EXISTS (SELECT 1 FROM outbox_events);

CREATE TABLE milestones_new (
    id TEXT PRIMARY KEY,
    calendar_id TEXT NOT NULL REFERENCES calendars (id),
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    location TEXT NOT NULL,
    color TEXT NOT NULL,
    date TEXT NOT NULL,
    time TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

INSERT INTO milestones_new
SELECT id, '0190f0a0-0000-7000-8000-00000000ca1e', title, description, location,
       color, date, time, created_at, updated_at
FROM milestones;

DROP TABLE milestones;
ALTER TABLE milestones_new RENAME TO milestones;
CREATE INDEX milestones_by_calendar ON milestones (calendar_id, date);
CREATE INDEX milestones_by_date ON milestones (date, time);

UPDATE outbox_events
SET payload = json_set(payload, '$.data.calendar_id', '0190f0a0-0000-7000-8000-00000000ca1e')
WHERE kind IN ('milestone_created', 'milestone_updated');


INSERT INTO outbox_events (seq, id, kind, entity_id, payload, occurred_at)
SELECT (SELECT COALESCE(MIN(seq), 1) - 1 FROM outbox_events),
       '0190f0a0-0000-7000-8000-0000000eca1e', 'calendar_created', id,
       json_object('type', 'calendar_created', 'data', json_object(
           'id', id, 'name', name, 'color', color,
           'created_at', created_at, 'updated_at', updated_at)),
       created_at
FROM calendars;
