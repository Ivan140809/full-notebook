// define the entity calendar, which groups milestones under a name and a color
use chrono::{DateTime, NaiveDate, Utc};
use serde::{Deserialize, Serialize};

use super::Color;
use crate::shared::{
    error::{DomainError, required_text},
    ids::CalendarId,
};

const MAX_NAME: usize = 80;

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct Calendar {
    pub id: CalendarId,
    pub name: String,
    /// Los dos colores que se mezclan al dibujarlo.
    pub color: Color,
    pub color_end: Color,
    /// Último día de un calendario temporal; `None` si es permanente.
    pub ends_on: Option<NaiveDate>,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}

/// Datos sin validar, tal como llegan del formulario.
#[derive(Debug, Clone)]
pub struct CalendarDraft {
    pub name: String,
    pub color: String,
    pub color_end: String,
    pub ends_on: Option<NaiveDate>,
}

impl Calendar {
    pub fn create(draft: &CalendarDraft, now: DateTime<Utc>) -> Result<Self, DomainError> {
        Self::build(CalendarId::new(), now, draft, now)
    }

    /// Conserva el id y la fecha de creación.
    pub fn edited(&self, draft: &CalendarDraft, now: DateTime<Utc>) -> Result<Self, DomainError> {
        Self::build(self.id, self.created_at, draft, now)
    }

    fn build(
        id: CalendarId,
        created_at: DateTime<Utc>,
        draft: &CalendarDraft,
        now: DateTime<Utc>,
    ) -> Result<Self, DomainError> {
        Ok(Self {
            id,
            name: required_text("El nombre", &draft.name, MAX_NAME)?,
            color: Color::parse(&draft.color)?,
            color_end: Color::parse(&draft.color_end)?,
            ends_on: draft.ends_on,
            created_at,
            updated_at: now,
        })
    }
}
