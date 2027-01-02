use domain::calendar::{CalendarEvent, Milestone, MilestoneDraft};

use super::{CalendarService, outbox_event};
use crate::error::AppResult;

impl CalendarService {
    pub fn create_milestone(&self, draft: &MilestoneDraft) -> AppResult<Milestone> {
        let now = self.clock.now();
        let milestone = Milestone::create(draft, now)?;
        let event = outbox_event(&CalendarEvent::MilestoneCreated(milestone.clone()), now)?;

        self.uow.run(&mut |tx| {
            tx.calendar().insert(&milestone)?;
            tx.append_event(&event)
        })?;
        Ok(milestone)
    }
}
