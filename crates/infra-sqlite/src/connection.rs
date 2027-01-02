use std::path::Path;
use application::error::{AppError, AppResult};
use rusqlite::{Connection, params};

// migrations to create the necessary tables for the application, including outbox_events, calendars, and milestones.
const MIGRATIONS: &[(&str, &str)] = &[
    ("0002_events_and_jobs", include_str!("../migrations/0002_events_and_jobs.sql"),
    ),
    ("0005_calendar", include_str!("../migrations/0005_calendar.sql"),
    ),
    ("0010_single_calendar", include_str!("../migrations/0010_single_calendar.sql"),
    ),
    ("0011_many_calendars", include_str!("../migrations/0011_many_calendars.sql"),
    ),
    ("0012_calendar_blend_and_end", include_str!("../migrations/0012_calendar_blend_and_end.sql"),
    ),
];

pub(crate) fn open(path: &Path) -> AppResult<Connection> {
    let mut connection = Connection::open(path).map_err(AppError::storage)?;
    connection
        .execute_batch(
            "PRAGMA journal_mode = WAL;
             PRAGMA foreign_keys = ON;
             PRAGMA busy_timeout = 5000;",
        )
        .map_err(AppError::storage)?;
    migrate(&mut connection).map_err(AppError::storage)?;
    Ok(connection)
}

fn migrate(connection: &mut Connection) -> rusqlite::Result<()> {
    connection
        .execute_batch("CREATE TABLE IF NOT EXISTS schema_migrations (name TEXT PRIMARY KEY);")?;
    for (name, sql) in MIGRATIONS {
        let tx = connection.transaction()?;
        let is_new = tx.execute(
            "INSERT OR IGNORE INTO schema_migrations (name) VALUES (?1)",
            params![name],
        )? == 1;
        if is_new {
            tx.execute_batch(sql)?;
        }
        tx.commit()?;
    }
    Ok(())
}
