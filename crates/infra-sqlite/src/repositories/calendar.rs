// This file contains the implementation of the CalendarRepository trait for the SqliteTransaction struct, which allows for inserting and retrieving calendars and milestones from the SQLite database.
use application::{
    error::{AppError, AppResult},
    ports::repositories::calendar::CalendarRepository,
};
use chrono::NaiveDate;
use domain::{
    calendar::{Color, Milestone},
    shared::{error::DomainError, ids::MilestoneId},
};
use rusqlite::{OptionalExtension, Row, params, types::Type};

use crate::unit_of_work::SqliteTransaction;

impl CalendarRepository for SqliteTransaction<'_> {
    fn insert(&self, milestone: &Milestone) -> AppResult<()> {
        self.tx
            .execute(
                "INSERT INTO milestones
                 (id, title, description, location, color, date, time, created_at, updated_at)
                 VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9)",
                params![
                    milestone.id.to_string(),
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
                "SELECT id, title, description, location, color, date, time, created_at, updated_at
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

    fn list(&self, from: NaiveDate, to: NaiveDate) -> AppResult<Vec<Milestone>> {
        // NULL va primero en SQLite: los hitos de todo el día encabezan cada fecha.
        self.tx
            .prepare_cached(
                "SELECT id, title, description, location, color, date, time, created_at, updated_at
                 FROM milestones WHERE date BETWEEN ?1 AND ?2
                 ORDER BY date, time, id",
            )
            .and_then(|mut statement| {
                statement
                    .query_map(params![from, to], read_milestone)?
                    .collect()
            })
            .map_err(AppError::storage)
    }
}

fn read_milestone(row: &Row<'_>) -> rusqlite::Result<Milestone> {
    Ok(Milestone {
        id: row
            .get::<_, String>(0)?
            .parse()
            .map_err(|error| invalid(0, error))?,
        title: row.get(1)?,
        description: row.get(2)?,
        location: row.get(3)?,
        color: Color::parse(&row.get::<_, String>(4)?).map_err(|error| invalid(4, error))?,
        date: row.get(5)?,
        time: row.get(6)?,
        created_at: row.get(7)?,
        updated_at: row.get(8)?,
    })
}

fn invalid(column: usize, error: DomainError) -> rusqlite::Error {
    rusqlite::Error::FromSqlConversionFailure(column, Type::Text, Box::new(error))
}
