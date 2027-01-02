
CREATE TABLE milestones_new (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    location TEXT NOT NULL,
    color TEXT NOT NULL,
    date TEXT NOT NULL,
    time TEXT,
    created_at  TEXT NOT NULL,
    updated_at  TEXT NOT NULL
);

INSERT INTO milestones_new
SELECT m.id, m.title, m.description, m.location, c.color, m.date, m.time,
       m.created_at, m.updated_at
FROM milestones m
JOIN calendars c ON c.id = m.calendar_id;


UPDATE outbox_events
SET payload = json_remove(
    json_set(
        payload,
        '$.data.color',
        (SELECT color FROM calendars
         WHERE id = json_extract(outbox_events.payload, '$.data.calendar_id'))
    ),
    '$.data.calendar_id'
)
WHERE kind = 'milestone_created';

DELETE FROM outbox_events WHERE kind = 'calendar_created';

DROP TABLE milestones;
DROP TABLE calendars;
ALTER TABLE milestones_new RENAME TO milestones;

CREATE INDEX milestones_by_date ON milestones (date, time);
