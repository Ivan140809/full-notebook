-- Cada calendario mezcla dos colores y puede ser temporal.
ALTER TABLE calendars ADD COLUMN color_end TEXT NOT NULL DEFAULT '';
UPDATE calendars SET color_end = color;

-- Último día de un calendario temporal; NULL si es permanente.
ALTER TABLE calendars ADD COLUMN ends_on TEXT;

UPDATE outbox_events
SET payload = json_set(payload,
    '$.data.color_end', json_extract(payload, '$.data.color'),
    '$.data.ends_on', NULL)
WHERE kind = 'calendar_created';
