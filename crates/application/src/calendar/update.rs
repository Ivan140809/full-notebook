use domain::{
    calendar::{Calendar, CalendarDraft, CalendarEvent, Milestone, MilestoneDraft},
    shared::ids::{CalendarId, MilestoneId},
};

use super::{CalendarService, outbox_event};
use crate::error::{AppError, AppResult};

impl CalendarService {
    pub fn update_calendar(&self, id: CalendarId, draft: &CalendarDraft) -> AppResult<Calendar> {
        let now = self.clock.now();
        let mut updated = None;
        self.uow.run(&mut |tx| {
            let current = tx
                .calendar()
                .find_calendar(id)?
                .ok_or(AppError::NotFound("El calendario"))?;
            let calendar = current.edited(draft, now)?;
            tx.calendar().update_calendar(&calendar)?;
            tx.append_event(&outbox_event(
                &CalendarEvent::CalendarUpdated(calendar.clone()),
                now,
            )?)?;
            updated = Some(calendar);
            Ok(())
        })?;
        updated.ok_or(AppError::NotFound("El calendario"))
    }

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
