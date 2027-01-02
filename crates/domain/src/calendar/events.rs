// expose the calendar module and its components for the domain layer and sincronize the calendar events with the event store
use serde::{Deserialize, Serialize};

use super::{Calendar, Milestone};
use crate::shared::ids::{CalendarId, MilestoneId};

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(tag = "type", content = "data", rename_all = "snake_case")]
pub enum CalendarEvent {
    CalendarCreated(Calendar),
    CalendarUpdated(Calendar),
    /// Incluye la eliminación de todos sus hitos.
    CalendarDeleted { id: CalendarId },
    MilestoneCreated(Milestone),
    MilestoneUpdated(Milestone),
    MilestoneDeleted { id: MilestoneId },
}

impl CalendarEvent {
    pub fn kind(&self) -> &'static str {
        match self {
            Self::CalendarCreated(_) => "calendar_created",
            Self::CalendarUpdated(_) => "calendar_updated",
            Self::CalendarDeleted { .. } => "calendar_deleted",
            Self::MilestoneCreated(_) => "milestone_created",
            Self::MilestoneUpdated(_) => "milestone_updated",
            Self::MilestoneDeleted { .. } => "milestone_deleted",
        }
    }

    pub fn entity_id(&self) -> String {
        match self {
            Self::CalendarCreated(calendar) | Self::CalendarUpdated(calendar) => {
                calendar.id.to_string()
            }
            Self::CalendarDeleted { id } => id.to_string(),
            Self::MilestoneCreated(milestone) | Self::MilestoneUpdated(milestone) => {
                milestone.id.to_string()
            }
            Self::MilestoneDeleted { id } => id.to_string(),
        }
    }
}
