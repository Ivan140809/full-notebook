use domain::{
    calendar::{Calendar, CalendarDraft, CalendarEvent, Milestone, MilestoneDraft},
    shared::ids::CalendarId,
};

use super::{CalendarService, outbox_event};
use crate::error::{AppError, AppResult};

impl CalendarService {
    pub fn create_calendar(&self, draft: &CalendarDraft) -> AppResult<Calendar> {
        let now = self.clock.now();
        let calendar = Calendar::create(draft, now)?;
        let event = outbox_event(&CalendarEvent::CalendarCreated(calendar.clone()), now)?;

        self.uow.run(&mut |tx| {
            tx.calendar().insert_calendar(&calendar)?;
            tx.append_event(&event)
        })?;
        Ok(calendar)
    }

    pub fn create_milestone(
        &self,
        calendar_id: CalendarId,
        draft: &MilestoneDraft,
    ) -> AppResult<Milestone> {
        let now = self.clock.now();
        let milestone = Milestone::create(calendar_id, draft, now)?;
        let event = outbox_event(&CalendarEvent::MilestoneCreated(milestone.clone()), now)?;

        self.uow.run(&mut |tx| {
            if !tx.calendar().calendar_exists(calendar_id)? {
                return Err(AppError::NotFound("El calendario"));
            }
            tx.calendar().insert(&milestone)?;
            tx.append_event(&event)
        })?;
        Ok(milestone)
    }
}
