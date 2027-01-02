use std::{path::Path, sync::Arc};

use application::{calendar::CalendarService, error::AppError};
use chrono::{NaiveDate, NaiveTime};
use domain::{
    calendar::{CalendarEvent, MilestoneDraft},
    shared::{clock::SystemClock, ids::MilestoneId},
};
use infra_sqlite::SqliteUnitOfWork;
use rusqlite::Connection;

fn service(path: &Path) -> CalendarService {
    CalendarService::new(
        Arc::new(SqliteUnitOfWork::open(path).unwrap()),
        Arc::new(SystemClock),
    )
}

fn day(day: u32) -> NaiveDate {
    NaiveDate::from_ymd_opt(2027, 1, day).unwrap()
}

fn draft(title: &str, date: NaiveDate) -> MilestoneDraft {
    MilestoneDraft {
        title: title.into(),
        description: "Detalle".into(),
        location: String::new(),
        color: "#3366ff".into(),
        date,
        time: None,
    }
}

fn event_kinds(path: &Path) -> Vec<String> {
    Connection::open(path)
        .unwrap()
        .prepare("SELECT kind FROM outbox_events ORDER BY seq")
        .unwrap()
        .query_map([], |row| row.get(0))
        .unwrap()
        .collect::<Result<_, _>>()
        .unwrap()
}

#[test]
fn milestones_survive_a_restart_in_order() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("test.db");

    let app = service(&path);
    let mut timed = draft("Con hora", day(5));
    timed.time = NaiveTime::from_hms_opt(9, 30, 0);
    let timed = app.create_milestone(&timed).unwrap();
    app.create_milestone(&draft("Todo el día", day(5))).unwrap();
    app.create_milestone(&draft("Fuera", day(20))).unwrap();
    drop(app);

    let found = service(&path).list_milestones(day(1), day(5)).unwrap();
    assert_eq!(found.len(), 2);
    assert_eq!(found[0].title, "Todo el día");
    assert_eq!(found[1], timed);
}

#[test]
fn edits_and_deletes_record_their_events() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("test.db");
    let app = service(&path);
    let original = app.create_milestone(&draft("Antes", day(5))).unwrap();

    let mut change = draft("Después", day(8));
    change.color = "#d64545".into();
    let edited = app.update_milestone(original.id, &change).unwrap();
    assert_eq!(edited.id, original.id);
    assert_eq!(edited.created_at, original.created_at);
    assert_eq!(edited.color.as_str(), "#d64545");
    assert_eq!(app.list_milestones(day(1), day(31)).unwrap(), vec![edited]);

    app.delete_milestone(original.id).unwrap();
    assert!(app.list_milestones(day(1), day(31)).unwrap().is_empty());
    assert_eq!(
        event_kinds(&path),
        ["milestone_created", "milestone_updated", "milestone_deleted"]
    );
}

#[test]
fn a_failed_operation_saves_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("test.db");
    let app = service(&path);
    let saved = app.create_milestone(&draft("Intacto", day(5))).unwrap();

    let missing = MilestoneId::new();
    assert!(matches!(
        app.update_milestone(missing, &draft("X", day(5))),
        Err(AppError::NotFound(_))
    ));
    assert!(matches!(
        app.delete_milestone(missing),
        Err(AppError::NotFound(_))
    ));
    assert!(matches!(
        app.update_milestone(saved.id, &draft(" ", day(9))),
        Err(AppError::Domain(_))
    ));

    assert_eq!(app.list_milestones(day(1), day(31)).unwrap(), vec![saved]);
    assert_eq!(event_kinds(&path), ["milestone_created"]);
}

#[test]
fn migration_keeps_milestones_and_gives_them_their_calendar_color() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("test.db");
    let id = MilestoneId::new();
    let old = Connection::open(&path).unwrap();
    old.execute_batch(include_str!("../migrations/0002_events_and_jobs.sql"))
        .unwrap();
    old.execute_batch(include_str!("../migrations/0005_calendar.sql"))
        .unwrap();
    let now = "2027-01-01T10:00:00Z";
    old.execute_batch(&format!(
        r##"CREATE TABLE schema_migrations (name TEXT PRIMARY KEY);
        INSERT INTO schema_migrations VALUES ('0002_events_and_jobs'), ('0005_calendar');
        INSERT INTO calendars VALUES ('c', 'Personal', '#aa00bb', '{now}', '{now}');
        INSERT INTO milestones
        VALUES ('{id}', 'c', 'Viejo', '', '', '2027-01-05', NULL, '{now}', '{now}');
        INSERT INTO outbox_events (id, kind, entity_id, payload, occurred_at) VALUES
        ('1', 'calendar_created', 'c', '{{}}', '{now}'),
        ('2', 'milestone_created', '{id}', '{{"type":"milestone_created","data":{{
            "id":"{id}","calendar_id":"c","title":"Viejo","description":"","location":"",
            "date":"2027-01-05","time":null,"created_at":"{now}","updated_at":"{now}"}}}}',
         '{now}');"##
    ))
    .unwrap();
    drop(old);

    let found = service(&path).list_milestones(day(1), day(31)).unwrap();
    assert_eq!(found.len(), 1);
    assert_eq!(found[0].color.as_str(), "#aa00bb");

    assert_eq!(event_kinds(&path), ["milestone_created"]);
    let payload: String = Connection::open(&path)
        .unwrap()
        .query_row("SELECT payload FROM outbox_events", [], |row| row.get(0))
        .unwrap();
    let event: CalendarEvent = serde_json::from_str(&payload).unwrap();
    assert_eq!(event, CalendarEvent::MilestoneCreated(found[0].clone()));
}
