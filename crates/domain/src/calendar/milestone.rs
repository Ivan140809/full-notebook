// define the entity milestone and its validation logic for the domain layer
use chrono::{DateTime, NaiveDate, NaiveTime, Utc};
use serde::{Deserialize, Serialize};

use super::Color;
use crate::shared::{
    error::{DomainError, limited_text, required_text},
    ids::MilestoneId,
};

const MAX_TITLE: usize = 160;
const MAX_DESCRIPTION: usize = 10_000;
const MAX_LOCATION: usize = 200;


#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct Milestone {
    pub id: MilestoneId,
    pub title: String,
    pub description: String,
    pub location: String,
    pub color: Color,
    pub date: NaiveDate,
    pub time: Option<NaiveTime>,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}


#[derive(Debug, Clone)]
pub struct MilestoneDraft {
    pub title: String,
    pub description: String,
    pub location: String,
    pub color: String,
    pub date: NaiveDate,
    pub time: Option<NaiveTime>,
}

impl Milestone {
    pub fn create(draft: &MilestoneDraft, now: DateTime<Utc>) -> Result<Self, DomainError> {
        Self::build(MilestoneId::new(), now, draft, now)
    }

    /// Conserva el id y la fecha de creación.
    pub fn edited(&self, draft: &MilestoneDraft, now: DateTime<Utc>) -> Result<Self, DomainError> {
        Self::build(self.id, self.created_at, draft, now)
    }

    fn build(
        id: MilestoneId,
        created_at: DateTime<Utc>,
        draft: &MilestoneDraft,
        now: DateTime<Utc>,
    ) -> Result<Self, DomainError> {
        Ok(Self {
            id,
            title: required_text("El título", &draft.title, MAX_TITLE)?,
            description: limited_text("La descripción", &draft.description, MAX_DESCRIPTION)?,
            location: limited_text("El lugar", &draft.location, MAX_LOCATION)?,
            color: Color::parse(&draft.color)?,
            date: draft.date,
            time: draft.time,
            created_at,
            updated_at: now,
        })
    }
}
