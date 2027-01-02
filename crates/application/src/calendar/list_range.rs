// functions that returns a all types of calendar events and milestones within a specified date range.
// It interacts with a unit of work to handle database transactions and uses an outbox pattern to synchronize events across devices.

use chrono::NaiveDate;
use domain::{
    calendar::{Calendar, Milestone},
    shared::{error::DomainError, ids::CalendarId},
};

use super::CalendarService;
use crate::error::AppResult;

impl CalendarService {
    pub fn list_calendars(&self) -> AppResult<Vec<Calendar>> {
        let mut calendars = Vec::new();
        self.uow.run(&mut |tx| {
            calendars = tx.calendar().list_calendars()?;
            Ok(())
        })?;
        Ok(calendars)
    }

    /// Sin `calendar_id` devuelve los hitos de todos los calendarios.
    pub fn list_milestones(
        &self,
        calendar_id: Option<CalendarId>,
        from: NaiveDate,
        to: NaiveDate,
    ) -> AppResult<Vec<Milestone>> {
        if from > to {
            return Err(DomainError::Invalid {
                field: "El rango de fechas",
            }
            .into());
        }
        let mut milestones = Vec::new();
        self.uow.run(&mut |tx| {
            milestones = tx.calendar().list(calendar_id, from, to)?;
            Ok(())
        })?;
        Ok(milestones)
    }
}
