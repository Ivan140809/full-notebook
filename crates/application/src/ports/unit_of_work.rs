use chrono::{DateTime, Utc};
use domain::shared::ids::EventId;
use super::repositories::calendar::CalendarRepository;
use crate::error::AppResult;

/// event ready to sent to the outbox for synchronization with other devices
pub struct OutboxEvent {
    pub id: EventId,
    pub kind: &'static str,
    pub entity_id: String,
    pub payload: String,
    pub occurred_at: DateTime<Utc>,
}

/// all of the elements are stored in the same transaction, so if one fails, all of them fail
pub trait Transaction {
    fn calendar(&self) -> &dyn CalendarRepository;
    fn append_event(&self, event: &OutboxEvent) -> AppResult<()>;
}

pub trait UnitOfWork: Send + Sync {
    /// Confirma si se devuelve ok con la transaccion realizada
    fn run(&self, work: &mut dyn FnMut(&dyn Transaction) -> AppResult<()>) -> AppResult<()>;
}
