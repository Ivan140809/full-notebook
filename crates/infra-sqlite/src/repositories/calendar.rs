// This file contains the implementation of the CalendarRepository trait for the SqliteTransaction struct, which allows for inserting and retrieving calendars and milestones from the SQLite database.
use std::str::FromStr;

use application::{
    error::{AppError, AppResult},
    ports::repositories::calendar::CalendarRepository,
};
use chrono::NaiveDate;
use domain::{
    calendar::{Calendar, Color, Milestone},
    shared::{error::DomainError, ids::{CalendarId, MilestoneId}},
};
use rusqlite::{OptionalExtension, Row, params, types::Type};

use crate::unit_of_work::SqliteTransaction;

impl CalendarRepository for SqliteTransaction<'_> {
    fn insert_calendar(&self, calendar: &Calendar) -> AppResult<()> {
        self.tx
            .execute(
                "INSERT INTO calendars
                 (id, name, color, color_end, ends_on, created_at, updated_at)
                 VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7)",
                params![
                    calendar.id.to_string(),
                    calendar.name,
                    calendar.color.as_str(),
                    calendar.color_end.as_str(),
                    calendar.ends_on,
                    calendar.created_at,
                    calendar.updated_at
                ],
            )
            .map_err(AppError::storage)?;
        Ok(())
    }

    fn find_calendar(&self, id: CalendarId) -> AppResult<Option<Calendar>> {
        self.tx
            .query_row(
                "SELECT id, name, color, color_end, ends_on, created_at, updated_at
                 FROM calendars WHERE id = ?1",
                params![id.to_string()],
                read_calendar,
            )
            .optional()
            .map_err(AppError::storage)
    }

    fn update_calendar(&self, calendar: &Calendar) -> AppResult<()> {
        self.tx
            .execute(
                "UPDATE calendars
                 SET name = ?2, color = ?3, color_end = ?4, ends_on = ?5, updated_at = ?6
                 WHERE id = ?1",
                params![
                    calendar.id.to_string(),
                    calendar.name,
                    calendar.color.as_str(),
                    calendar.color_end.as_str(),
                    calendar.ends_on,
                    calendar.updated_at
                ],
            )
            .map_err(AppError::storage)?;
        Ok(())
    }

    fn delete_calendar(&self, id: CalendarId) -> AppResult<bool> {
        let id = id.to_string();
        self.tx
            .execute("DELETE FROM milestones WHERE calendar_id = ?1", params![id])
            .and_then(|_| {
                self.tx
                    .execute("DELETE FROM calendars WHERE id = ?1", params![id])
            })
            .map(|deleted| deleted > 0)
            .map_err(AppError::storage)
    }

    fn calendar_exists(&self, id: CalendarId) -> AppResult<bool> {
        self.tx
            .query_row(
                "SELECT EXISTS (SELECT 1 FROM calendars WHERE id = ?1)",
                params![id.to_string()],
                |row| row.get(0),
            )
            .map_err(AppError::storage)
    }

    fn list_calendars(&self) -> AppResult<Vec<Calendar>> {
        // Los ids v7 crecen con el tiempo: ordenan por antigüedad.
        self.tx
            .prepare_cached(
                "SELECT id, name, color, color_end, ends_on, created_at, updated_at
                 FROM calendars ORDER BY id",
            )
            .and_then(|mut statement| statement.query_map([], read_calendar)?.collect())
            .map_err(AppError::storage)
    }

    fn insert(&self, milestone: &Milestone) -> AppResult<()> {
        self.tx
            .execute(
                "INSERT INTO milestones
                 (id, calendar_id, title, description, location, color, date, time,
                  created_at, updated_at)
                 VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10)",
                params![
                    milestone.id.to_string(),
                    milestone.calendar_id.to_string(),
                    milestone.title,
                    milestone.description,
                    milestone.location,
                    milestone.color.as_str(),
                    milestone.date,
                    milestone.time,
                    milestone.created_at,
                    milestone.updated_at
                ],
            )
            .map_err(AppError::storage)?;
        Ok(())
    }

    fn find(&self, id: MilestoneId) -> AppResult<Option<Milestone>> {
        self.tx
            .query_row(
                "SELECT id, calendar_id, title, description, location, color, date, time, created_at, updated_at
                 FROM milestones WHERE id = ?1",
                params![id.to_string()],
                read_milestone,
            )
            .optional()
            .map_err(AppError::storage)
    }

    fn update(&self, milestone: &Milestone) -> AppResult<()> {
        self.tx
            .execute(
                "UPDATE milestones
                 SET title = ?2, description = ?3, location = ?4, color = ?5,
                     date = ?6, time = ?7, updated_at = ?8
                 WHERE id = ?1",
                params![
                    milestone.id.to_string(),
                    milestone.title,
                    milestone.description,
                    milestone.location,
                    milestone.color.as_str(),
                    milestone.date,
                    milestone.time,
                    milestone.updated_at
                ],
            )
            .map_err(AppError::storage)?;
        Ok(())
    }

    fn delete(&self, id: MilestoneId) -> AppResult<bool> {
        self.tx
            .execute(
                "DELETE FROM milestones WHERE id = ?1",
                params![id.to_string()],
            )
            .map(|deleted| deleted > 0)
            .map_err(AppError::storage)
    }

    fn list(
        &self,
        calendar_id: Option<CalendarId>,
        from: NaiveDate,
        to: NaiveDate,
    ) -> AppResult<Vec<Milestone>> {
        // NULL va primero en SQLite: los hitos de todo el día encabezan cada fecha.
        self.tx
            .prepare_cached(
                "SELECT id, calendar_id, title, description, location, color, date, time, created_at, updated_at
                 FROM milestones WHERE date BETWEEN ?1 AND ?2
                   AND (?3 IS NULL OR calendar_id = ?3)
                 ORDER BY date, time, id",
            )
            .and_then(|mut statement| {
                statement
                    .query_map(params![from, to, calendar_id.map(|id| id.to_string())], read_milestone)?
                    .collect()
            })
            .map_err(AppError::storage)
    }
}

fn read_calendar(row: &Row<'_>) -> rusqlite::Result<Calendar> {
    Ok(Calendar {
        id: parse_id(row, 0)?,
        name: row.get(1)?,
        color: read_color(row, 2)?,
        color_end: read_color(row, 3)?,
        ends_on: row.get(4)?,
        created_at: row.get(5)?,
        updated_at: row.get(6)?,
    })
}

fn read_milestone(row: &Row<'_>) -> rusqlite::Result<Milestone> {
    Ok(Milestone {
        id: parse_id(row, 0)?,
        calendar_id: parse_id(row, 1)?,
        title: row.get(2)?,
        description: row.get(3)?,
        location: row.get(4)?,
        color: read_color(row, 5)?,
        date: row.get(6)?,
        time: row.get(7)?,
        created_at: row.get(8)?,
        updated_at: row.get(9)?,
    })
}

fn read_color(row: &Row<'_>, column: usize) -> rusqlite::Result<Color> {
    Color::parse(&row.get::<_, String>(column)?).map_err(|error| invalid(column, error))
}

fn parse_id<T: FromStr<Err = DomainError>>(row: &Row<'_>, column: usize) -> rusqlite::Result<T> {
    row.get::<_, String>(column)?
        .parse()
        .map_err(|error| invalid(column, error))
}

fn invalid(column: usize, error: DomainError) -> rusqlite::Error {
    rusqlite::Error::FromSqlConversionFailure(column, Type::Text, Box::new(error))
}
