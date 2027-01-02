use chrono::{DateTime, Utc};

/// the time extracted for the domain layer, this trait allows for the implementation of different clock sources, such as system clock or mock clock for testing purposes.
pub trait Clock: Send + Sync {
    fn now(&self) -> DateTime<Utc>;
}

pub struct SystemClock;
// real version in production with the system clock
impl Clock for SystemClock {
    fn now(&self) -> DateTime<Utc> {
        Utc::now()
    }
}