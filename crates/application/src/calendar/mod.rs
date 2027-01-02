// defines a calendar service that provides functionality for creating and managing calendar events and milestones, as well as listing them within a specified date range. 
// It interacts with a unit of work to handle database transactions and uses an outbox pattern to synchronize events across devices.
mod create;
mod delete;
mod list_range;
mod update;

use std::sync::Arc;
use chrono::{DateTime, Utc};
use domain::{
    calendar::CalendarEvent,
    shared::{clock::Clock, ids::EventId},
};

use crate::{
    error::{AppError, AppResult},
    ports::unit_of_work::{OutboxEvent, UnitOfWork},
};

#[derive(Clone)]
pub struct CalendarService {
    uow: Arc<dyn UnitOfWork>,
    clock: Arc<dyn Clock>,
}

impl CalendarService {
    pub fn new(uow: Arc<dyn UnitOfWork>, clock: Arc<dyn Clock>) -> Self {
        Self { uow, clock }
    }
}

fn outbox_event(event: &CalendarEvent, occurred_at: DateTime<Utc>) -> AppResult<OutboxEvent> {
    Ok(OutboxEvent {
        id: EventId::new(),
        kind: event.kind(),
        entity_id: event.entity_id(),
        payload: serde_json::to_string(event).map_err(AppError::storage)?,
        occurred_at,
    })
}
