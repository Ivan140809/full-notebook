// expose the calendar module and its components for the domain layer 
#[allow(clippy::module_inception)]
mod calendar;
mod color;
mod events;
mod milestone;

pub use calendar::{Calendar, CalendarDraft};
pub use color::Color;
pub use events::CalendarEvent;
pub use milestone::{Milestone, MilestoneDraft};
