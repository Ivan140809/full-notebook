// expose the calendar module and its components for the domain layer 
mod color;
mod events;
mod milestone;

pub use color::Color;
pub use events::CalendarEvent;
pub use milestone::{Milestone, MilestoneDraft};
