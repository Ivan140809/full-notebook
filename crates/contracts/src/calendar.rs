// data that is sent to and received from the calendar service, including requests for creating calendars and milestones, as well as data transfer objects (DTOs) for calendars and milestones.
use chrono::NaiveDate;
use serde::{Deserialize, Serialize};

/// `date` viaja como AAAA-MM-DD y `time` como HH:MM, vacío si es todo el día.
#[derive(Debug, Deserialize)]
pub struct MilestoneInput {
    pub title: String,
    pub description: String,
    pub location: String,
    pub color: String,
    pub date: NaiveDate,
    pub time: String,
}

#[derive(Debug, Deserialize)]
pub struct UpdateMilestoneRequest {
    pub id: String,
    pub milestone: MilestoneInput,
}

#[derive(Debug, Deserialize)]
pub struct DeleteMilestoneRequest {
    pub id: String,
}

#[derive(Debug, Deserialize)]
pub struct MilestoneRangeRequest {
    pub from: NaiveDate,
    pub to: NaiveDate,
}

#[derive(Debug, Serialize)]
pub struct MilestoneDto {
    pub id: String,
    pub title: String,
    pub description: String,
    pub location: String,
    pub color: String,
    pub date: NaiveDate,
    pub time: String,
}
