use domain::{calendar::CalendarEvent, shared::ids::MilestoneId};

use super::{CalendarService, outbox_event};
use crate::error::{AppError, AppResult};

impl CalendarService {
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
