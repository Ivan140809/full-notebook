use std::{
    path::Path,
    sync::{Mutex, PoisonError},
};
use application::{
    error::{AppError, AppResult},
    ports::{
        repositories::calendar::CalendarRepository,
        unit_of_work::{OutboxEvent, Transaction, UnitOfWork},
    },
};
use rusqlite::Connection;

use crate::{connection, event_log};

pub struct SqliteUnitOfWork {
    connection: Mutex<Connection>,
}

impl SqliteUnitOfWork {
    pub fn open(path: &Path) -> AppResult<Self> {
        Ok(Self {
            connection: Mutex::new(connection::open(path)?),
        })
    }
}

pub(crate) struct SqliteTransaction<'a> {
    pub(crate) tx: rusqlite::Transaction<'a>,
}

impl Transaction for SqliteTransaction<'_> {
    fn calendar(&self) -> &dyn CalendarRepository {
        self
    }

    fn append_event(&self, event: &OutboxEvent) -> AppResult<()> {
        event_log::append(&self.tx, event)
    }
}

impl UnitOfWork for SqliteUnitOfWork {
    fn run(&self, work: &mut dyn FnMut(&dyn Transaction) -> AppResult<()>) -> AppResult<()> {
        // Si otro hilo falló, su transacción ya se revirtió: la conexión sirve.
        let mut connection = self
            .connection
            .lock()
            .unwrap_or_else(PoisonError::into_inner);
        let transaction = SqliteTransaction {
            tx: connection.transaction().map_err(AppError::storage)?,
        };
        work(&transaction)?;
        transaction.tx.commit().map_err(AppError::storage)
    }
}
