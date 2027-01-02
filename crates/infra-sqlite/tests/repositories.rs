use std::{path::Path, sync::Arc};

use application::{calendar::CalendarService, error::AppError};
use chrono::{NaiveDate, NaiveTime};
use domain::{
    calendar::{CalendarDraft, CalendarEvent, MilestoneDraft},
    shared::{clock::SystemClock, ids::{CalendarId, MilestoneId}},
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

fn calendar_draft(name: &str) -> CalendarDraft {
    CalendarDraft {
        name: name.into(),
        color: "#8b5cf6".into(),
        color_end: "#2dd4bf".into(),
        ends_on: None,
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
    let calendar = app.create_calendar(&calendar_draft("Personal")).unwrap().id;
    let mut timed = draft("Con hora", day(5));
    timed.time = NaiveTime::from_hms_opt(9, 30, 0);
    let timed = app.create_milestone(calendar, &timed).unwrap();
    app.create_milestone(calendar, &draft("Todo el día", day(5))).unwrap();
    app.create_milestone(calendar, &draft("Fuera", day(20))).unwrap();
    drop(app);

    let found = service(&path).list_milestones(None, day(1), day(5)).unwrap();
    assert_eq!(found.len(), 2);
    assert_eq!(found[0].title, "Todo el día");
    assert_eq!(found[1], timed);
}

#[test]
fn edits_and_deletes_record_their_events() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("test.db");
    let app = service(&path);
    let calendar = app.create_calendar(&calendar_draft("Personal")).unwrap().id;
    let original = app.create_milestone(calendar, &draft("Antes", day(5))).unwrap();

    let mut change = draft("Después", day(8));
    change.color = "#d64545".into();
    let edited = app.update_milestone(original.id, &change).unwrap();
    assert_eq!(edited.id, original.id);
    assert_eq!(edited.created_at, original.created_at);
    assert_eq!(edited.color.as_str(), "#d64545");
    assert_eq!(app.list_milestones(None, day(1), day(31)).unwrap(), vec![edited]);

    app.delete_milestone(original.id).unwrap();
    assert!(app.list_milestones(None, day(1), day(31)).unwrap().is_empty());
    assert_eq!(
        event_kinds(&path),
        [
            "calendar_created",
            "milestone_created",
            "milestone_updated",
            "milestone_deleted"
        ]
    );
}

#[test]
fn a_failed_operation_saves_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("test.db");
    let app = service(&path);
    let calendar = app.create_calendar(&calendar_draft("Personal")).unwrap().id;
    let saved = app.create_milestone(calendar, &draft("Intacto", day(5))).unwrap();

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

    assert!(matches!(
        app.create_milestone(CalendarId::new(), &draft("Huérfano", day(5))),
        Err(AppError::NotFound(_))
    ));
    assert_eq!(app.list_milestones(None, day(1), day(31)).unwrap(), vec![saved]);
    assert_eq!(event_kinds(&path), ["calendar_created", "milestone_created"]);
}

#[test]
fn migrations_keep_old_milestones_inside_an_initial_calendar() {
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

    let app = service(&path);
    let calendars = app.list_calendars().unwrap();
    assert_eq!(calendars.len(), 1);
    let found = app
        .list_milestones(Some(calendars[0].id), day(1), day(31))
        .unwrap();
    assert_eq!(found.len(), 1);
    assert_eq!(found[0].color.as_str(), "#aa00bb");

    // El calendario se envía antes que el hito que contiene.
    let events: Vec<CalendarEvent> = Connection::open(&path)
        .unwrap()
        .prepare("SELECT payload FROM outbox_events ORDER BY seq")
        .unwrap()
        .query_map([], |row| row.get::<_, String>(0))
        .unwrap()
        .map(|payload| serde_json::from_str(&payload.unwrap()).unwrap())
        .collect();
    assert_eq!(
        events,
        [
            CalendarEvent::CalendarCreated(calendars[0].clone()),
            CalendarEvent::MilestoneCreated(found[0].clone()),
        ]
    );
}

#[test]
fn a_new_install_starts_without_calendars() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("test.db");
    assert!(service(&path).list_calendars().unwrap().is_empty());
    assert!(event_kinds(&path).is_empty());
}

#[test]
fn each_calendar_lists_only_its_milestones() {
    let dir = tempfile::tempdir().unwrap();
    let app = service(&dir.path().join("test.db"));
    let first = app.create_calendar(&calendar_draft("Horario")).unwrap();
    let second = app.create_calendar(&calendar_draft("Reuniones")).unwrap();
    let class = app.create_milestone(first.id, &draft("Clase", day(5))).unwrap();
    app.create_milestone(second.id, &draft("Equipo", day(5))).unwrap();

    assert_eq!(app.list_calendars().unwrap(), vec![first.clone(), second]);
    let only_first = app.list_milestones(Some(first.id), day(1), day(31)).unwrap();
    assert_eq!(only_first, vec![class]);
    assert_eq!(app.list_milestones(None, day(1), day(31)).unwrap().len(), 2);
}

#[test]
fn a_calendar_can_be_renamed_blended_and_made_temporary() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("test.db");
    let app = service(&path);
    let original = app.create_calendar(&calendar_draft("Viaje")).unwrap();

    let mut change = calendar_draft("Viaje a Perú");
    change.color_end = "#fbbf24".into();
    change.ends_on = Some(day(20));
    let edited = app.update_calendar(original.id, &change).unwrap();

    assert_eq!(edited.created_at, original.created_at);
    assert_eq!(edited.ends_on, Some(day(20)));
    assert_eq!(app.list_calendars().unwrap(), vec![edited]);
    assert_eq!(event_kinds(&path), ["calendar_created", "calendar_updated"]);
}

#[test]
fn deleting_a_calendar_removes_only_its_milestones() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("test.db");
    let app = service(&path);
    let gone = app.create_calendar(&calendar_draft("Viejo")).unwrap();
    let kept = app.create_calendar(&calendar_draft("Actual")).unwrap();
    app.create_milestone(gone.id, &draft("Se va", day(5))).unwrap();
    let stays = app.create_milestone(kept.id, &draft("Se queda", day(5))).unwrap();

    app.delete_calendar(gone.id).unwrap();

    assert_eq!(app.list_calendars().unwrap(), vec![kept]);
    assert_eq!(app.list_milestones(None, day(1), day(31)).unwrap(), vec![stays]);
    assert_eq!(event_kinds(&path).last().unwrap(), "calendar_deleted");
    assert!(matches!(
        app.delete_calendar(gone.id),
        Err(AppError::NotFound(_))
    ));
}
