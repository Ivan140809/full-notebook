// This file contains the implementation of the event log for the application, which is responsible for storing and retrieving events from the SQLite database.
use application::{
    error::{AppError, AppResult},
    ports::unit_of_work::OutboxEvent,
};
use rusqlite::{Connection, params};

pub(crate) fn append(connection: &Connection, event: &OutboxEvent) -> AppResult<()> {
    connection
        .execute(
            "INSERT INTO outbox_events (id, kind, entity_id, payload, occurred_at)
             VALUES (?1, ?2, ?3, ?4, ?5)",
            params![
                event.id.to_string(),
                event.kind,
                event.entity_id,
                event.payload,
                event.occurred_at
            ],
        )
        .map_err(AppError::storage)?;
    Ok(())
}
