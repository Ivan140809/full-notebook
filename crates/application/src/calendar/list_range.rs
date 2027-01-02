// functions that returns a all types of calendar events and milestones within a specified date range.
// It interacts with a unit of work to handle database transactions and uses an outbox pattern to synchronize events across devices.

use chrono::NaiveDate;
use domain::{calendar::Milestone, shared::error::DomainError};

use super::CalendarService;
use crate::error::AppResult;

impl CalendarService {
    pub fn list_milestones(&self, from: NaiveDate, to: NaiveDate) -> AppResult<Vec<Milestone>> {
        if from > to {
            return Err(DomainError::Invalid {
                field: "El rango de fechas",
            }
            .into());
        }
        let mut milestones = Vec::new();
        self.uow.run(&mut |tx| {
            milestones = tx.calendar().list(from, to)?;
            Ok(())
        })?;
        Ok(milestones)
    }
}
