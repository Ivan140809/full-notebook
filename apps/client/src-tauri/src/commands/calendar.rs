// defines the commands that can be executed by the client. These commands are exposed to the frontend via Tauri, and they interact with the application layer to perform the necessary operations. The commands include creating and listing calendars and milestones, as well as converting domain models into DTOs for transmission to the frontend.
use std::str::FromStr;

use chrono::{NaiveDate, NaiveTime};
use contracts::calendar::{
    CalendarDto, CalendarInput, CreateMilestoneRequest, DeleteCalendarRequest,
    DeleteMilestoneRequest, MilestoneDto, MilestoneInput, MilestoneRangeRequest,
    UpdateCalendarRequest, UpdateMilestoneRequest,
};
use domain::{
    calendar::{Calendar, CalendarDraft, Milestone, MilestoneDraft},
    shared::error::DomainError,
};
use tauri::State;

use super::{CommandResult, to_error};
use crate::state::AppState;

const DATE_FORMAT: &str = "%Y-%m-%d";
const TIME_FORMAT: &str = "%H:%M";

#[tauri::command(async)]
pub fn create_calendar(
    state: State<'_, AppState>,
    request: CalendarInput,
) -> CommandResult<CalendarDto> {
    let draft = calendar_draft(request).map_err(|error| to_error(error.into()))?;
    state
        .calendar
        .create_calendar(&draft)
        .map(calendar_dto)
        .map_err(to_error)
}

#[tauri::command(async)]
pub fn update_calendar(
    state: State<'_, AppState>,
    request: UpdateCalendarRequest,
) -> CommandResult<CalendarDto> {
    let id = parse_id(&request.id)?;
    let draft = calendar_draft(request.calendar).map_err(|error| to_error(error.into()))?;
    state
        .calendar
        .update_calendar(id, &draft)
        .map(calendar_dto)
        .map_err(to_error)
}

#[tauri::command(async)]
pub fn delete_calendar(
    state: State<'_, AppState>,
    request: DeleteCalendarRequest,
) -> CommandResult<()> {
    let id = parse_id(&request.id)?;
    state.calendar.delete_calendar(id).map_err(to_error)
}

#[tauri::command(async)]
pub fn list_calendars(state: State<'_, AppState>) -> CommandResult<Vec<CalendarDto>> {
    let calendars = state.calendar.list_calendars().map_err(to_error)?;
    Ok(calendars.into_iter().map(calendar_dto).collect())
}

#[tauri::command(async)]
pub fn create_milestone(
    state: State<'_, AppState>,
    request: CreateMilestoneRequest,
) -> CommandResult<MilestoneDto> {
    let calendar_id = parse_id(&request.calendar_id)?;
    let draft = milestone_draft(request.milestone).map_err(|error| to_error(error.into()))?;
    state
        .calendar
        .create_milestone(calendar_id, &draft)
        .map(milestone_dto)
        .map_err(to_error)
}

#[tauri::command(async)]
pub fn update_milestone(
    state: State<'_, AppState>,
    request: UpdateMilestoneRequest,
) -> CommandResult<MilestoneDto> {
    let id = parse_id(&request.id)?;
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
    let id = parse_id(&request.id)?;
    state.calendar.delete_milestone(id).map_err(to_error)
}

#[tauri::command(async)]
pub fn list_milestones(
    state: State<'_, AppState>,
    request: MilestoneRangeRequest,
) -> CommandResult<Vec<MilestoneDto>> {
    let calendar_id = match request.calendar_id.as_str() {
        "" => None,
        id => Some(parse_id(id)?),
    };
    let milestones = state
        .calendar
        .list_milestones(calendar_id, request.from, request.to)
        .map_err(to_error)?;
    Ok(milestones.into_iter().map(milestone_dto).collect())
}

fn parse_id<T: FromStr<Err = DomainError>>(value: &str) -> CommandResult<T> {
    value
        .parse()
        .map_err(|error: DomainError| to_error(error.into()))
}

fn calendar_draft(input: CalendarInput) -> Result<CalendarDraft, DomainError> {
    let ends_on = match input.ends_on.as_str() {
        "" => None,
        value => Some(
            NaiveDate::parse_from_str(value, DATE_FORMAT).map_err(|_| DomainError::Invalid {
                field: "La fecha de fin",
            })?,
        ),
    };
    Ok(CalendarDraft {
        name: input.name,
        color: input.color,
        color_end: input.color_end,
        ends_on,
    })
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

fn calendar_dto(calendar: Calendar) -> CalendarDto {
    CalendarDto {
        id: calendar.id.to_string(),
        name: calendar.name,
        color: calendar.color.as_str().to_owned(),
        color_end: calendar.color_end.as_str().to_owned(),
        ends_on: calendar
            .ends_on
            .map(|date| date.format(DATE_FORMAT).to_string())
            .unwrap_or_default(),
    }
}

fn milestone_dto(milestone: Milestone) -> MilestoneDto {
    MilestoneDto {
        id: milestone.id.to_string(),
        calendar_id: milestone.calendar_id.to_string(),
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
