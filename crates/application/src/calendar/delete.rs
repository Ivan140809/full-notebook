use domain::{calendar::CalendarEvent, shared::ids::{CalendarId, MilestoneId}};

use super::{CalendarService, outbox_event};
use crate::error::{AppError, AppResult};

impl CalendarService {
    /// Elimina el calendario junto con todos sus hitos.
    pub fn delete_calendar(&self, id: CalendarId) -> AppResult<()> {
        let event = outbox_event(
            &CalendarEvent::CalendarDeleted { id },
            self.clock.now(),
        )?;
        self.uow.run(&mut |tx| {
            if !tx.calendar().delete_calendar(id)? {
                return Err(AppError::NotFound("El calendario"));
            }
            tx.append_event(&event)
        })
    }

    pub fn delete_milestone(&self, id: MilestoneId) -> AppResult<()> {
        let event = outbox_event(
            &CalendarEvent::MilestoneDeleted { id },
            self.clock.now(),
        )?;
        self.uow.run(&mut |tx| {
            if !tx.calendar().delete(id)? {
                return Err(AppError::NotFound("El hito"));
            }
            tx.append_event(&event)
        })
    }
}
