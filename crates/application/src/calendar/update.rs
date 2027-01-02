use domain::{
    calendar::{CalendarEvent, Milestone, MilestoneDraft},
    shared::ids::MilestoneId,
};

use super::{CalendarService, outbox_event};
use crate::error::{AppError, AppResult};

impl CalendarService {
    pub fn update_milestone(
        &self,
        id: MilestoneId,
        draft: &MilestoneDraft,
    ) -> AppResult<Milestone> {
        let now = self.clock.now();
        let mut updated = None;
        self.uow.run(&mut |tx| {
            let current = tx
                .calendar()
                .find(id)?
                .ok_or(AppError::NotFound("El hito"))?;
            let milestone = current.edited(draft, now)?;
            tx.calendar().update(&milestone)?;
            tx.append_event(&outbox_event(
                &CalendarEvent::MilestoneUpdated(milestone.clone()),
                now,
            )?)?;
            updated = Some(milestone);
            Ok(())
        })?;
        updated.ok_or(AppError::NotFound("El hito"))
    }
}
