use std::{error::Error, fs, path::Path, sync::Arc};
use application::calendar::CalendarService;
use domain::shared::clock::SystemClock;
use infra_sqlite::SqliteUnitOfWork;

pub struct AppState {
    pub calendar: CalendarService,
}
// represents the app state, which includes the calendar service and any other services that may be added in the future. It is initialized with a data directory path, which is used to create the necessary directories and initialize the SQLite unit of work for the application.
impl AppState {
    pub fn new(data_dir: &Path) -> Result<Self, Box<dyn Error>> {
        fs::create_dir_all(data_dir)?;
        let uow = Arc::new(SqliteUnitOfWork::open(&data_dir.join("notebook.db"))?);
        Ok(Self {
            calendar: CalendarService::new(uow, Arc::new(SystemClock)),
        })
    }
}
