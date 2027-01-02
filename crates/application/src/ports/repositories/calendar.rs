use chrono::NaiveDate;
use domain::{
    calendar::{Calendar, Milestone},
    shared::ids::{CalendarId, MilestoneId},
};

use crate::error::AppResult;

pub trait CalendarRepository {
    fn insert_calendar(&self, calendar: &Calendar) -> AppResult<()>;
    fn find_calendar(&self, id: CalendarId) -> AppResult<Option<Calendar>>;
    fn update_calendar(&self, calendar: &Calendar) -> AppResult<()>;
    /// Borra también sus hitos. Devuelve `false` si no existía.
    fn delete_calendar(&self, id: CalendarId) -> AppResult<bool>;
    fn calendar_exists(&self, id: CalendarId) -> AppResult<bool>;
    /// Del más antiguo al más nuevo.
    fn list_calendars(&self) -> AppResult<Vec<Calendar>>;
    fn insert(&self, milestone: &Milestone) -> AppResult<()>;
    fn find(&self, id: MilestoneId) -> AppResult<Option<Milestone>>;
    fn update(&self, milestone: &Milestone) -> AppResult<()>;
    /// Devuelve `false` si no existía.
    fn delete(&self, id: MilestoneId) -> AppResult<bool>;
    /// Incluye ambos extremos; sin calendario, los hitos de todos.
    fn list(
        &self,
        calendar_id: Option<CalendarId>,
        from: NaiveDate,
        to: NaiveDate,
    ) -> AppResult<Vec<Milestone>>;
}
