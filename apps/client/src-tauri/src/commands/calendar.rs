// defines the commands that can be executed by the client. These commands are exposed to the frontend via Tauri, and they interact with the application layer to perform the necessary operations. The commands include creating and listing calendars and milestones, as well as converting domain models into DTOs for transmission to the frontend.
use chrono::NaiveTime;
use contracts::calendar::{
    DeleteMilestoneRequest, MilestoneDto, MilestoneInput, MilestoneRangeRequest,
    UpdateMilestoneRequest,
};
use domain::{
    calendar::{Milestone, MilestoneDraft},
    shared::{error::DomainError, ids::MilestoneId},
};
use tauri::State;

use super::{CommandResult, to_error};
use crate::state::AppState;

const TIME_FORMAT: &str = "%H:%M";

#[tauri::command(async)]
pub fn create_milestone(
    state: State<'_, AppState>,
    request: MilestoneInput,
) -> CommandResult<MilestoneDto> {
    let draft = milestone_draft(request).map_err(|error| to_error(error.into()))?;
    state
        .calendar
        .create_milestone(&draft)
        .map(milestone_dto)
        .map_err(to_error)
}

#[tauri::command(async)]
pub fn update_milestone(
    state: State<'_, AppState>,
    request: UpdateMilestoneRequest,
) -> CommandResult<MilestoneDto> {
    let id = milestone_id(&request.id)?;
    let draft = milestone_draft(request.milestone).map_err(|error| to_error(error.into()))?;
    state
        .calendar
        .update_milestone(id, &draft)
        .map(milestone_dto)
        .map_err(to_error)
}

#[tauri::command(async)]
pub fn delete_milestone(
    state: State<'_, AppState>,
    request: DeleteMilestoneRequest,
) -> CommandResult<()> {
    let id = milestone_id(&request.id)?;
    state.calendar.delete_milestone(id).map_err(to_error)
}

#[tauri::command(async)]
pub fn list_milestones(
    state: State<'_, AppState>,
    request: MilestoneRangeRequest,
) -> CommandResult<Vec<MilestoneDto>> {
    let milestones = state
        .calendar
        .list_milestones(request.from, request.to)
        .map_err(to_error)?;
    Ok(milestones.into_iter().map(milestone_dto).collect())
}

fn milestone_id(value: &str) -> CommandResult<MilestoneId> {
    value
        .parse()
        .map_err(|error: DomainError| to_error(error.into()))
}

fn milestone_draft(input: MilestoneInput) -> Result<MilestoneDraft, DomainError> {
    let time = match input.time.as_str() {
        "" => None,
        value => Some(
            NaiveTime::parse_from_str(value, TIME_FORMAT)
                .map_err(|_| DomainError::Invalid { field: "La hora" })?,
        ),
    };
    Ok(MilestoneDraft {
        title: input.title,
        description: input.description,
        location: input.location,
        color: input.color,
        date: input.date,
        time,
    })
}

fn milestone_dto(milestone: Milestone) -> MilestoneDto {
    MilestoneDto {
        id: milestone.id.to_string(),
        title: milestone.title,
        description: milestone.description,
        location: milestone.location,
        color: milestone.color.as_str().to_owned(),
        date: milestone.date,
        time: milestone
            .time
            .map(|time| time.format(TIME_FORMAT).to_string())
            .unwrap_or_default(),
    }
}
