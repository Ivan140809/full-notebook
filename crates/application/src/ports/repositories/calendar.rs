use chrono::NaiveDate;
use domain::{calendar::Milestone, shared::ids::MilestoneId};

use crate::error::AppResult;

pub trait CalendarRepository {
    fn insert(&self, milestone: &Milestone) -> AppResult<()>;
    fn find(&self, id: MilestoneId) -> AppResult<Option<Milestone>>;
    fn update(&self, milestone: &Milestone) -> AppResult<()>;
    /// Devuelve `false` si no existía.
    fn delete(&self, id: MilestoneId) -> AppResult<bool>;
    /// Incluye ambos extremos.
    fn list(&self, from: NaiveDate, to: NaiveDate) -> AppResult<Vec<Milestone>>;
}
