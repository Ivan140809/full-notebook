// expose the calendar module and its components for the domain layer and sincronize the calendar events with the event store
use serde::{Deserialize, Serialize};

use super::Milestone;
use crate::shared::ids::MilestoneId;

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(tag = "type", content = "data", rename_all = "snake_case")]
pub enum CalendarEvent {
    MilestoneCreated(Milestone),
    MilestoneUpdated(Milestone),
    MilestoneDeleted { id: MilestoneId },
}

impl CalendarEvent {
    pub fn kind(&self) -> &'static str {
        match self {
            Self::MilestoneCreated(_) => "milestone_created",
            Self::MilestoneUpdated(_) => "milestone_updated",
            Self::MilestoneDeleted { .. } => "milestone_deleted",
        }
    }

    pub fn entity_id(&self) -> String {
        match self {
            Self::MilestoneCreated(milestone) | Self::MilestoneUpdated(milestone) => {
                milestone.id.to_string()
            }
            Self::MilestoneDeleted { id } => id.to_string(),
        }
    }
}
