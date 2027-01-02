// definition of domain errors and validation functions for the domain layer
use thiserror::Error;

#[derive(Debug, Clone, PartialEq, Eq, Error)]
// domain errors for the domain layer
pub enum DomainError {
    #[error("{field} es obligatorio")]
    Required { field: &'static str },
    #[error("{field} admite máximo {max} caracteres")]
    TooLong { field: &'static str, max: usize },
    #[error("{field} no es válido")]
    Invalid { field: &'static str },
}

pub(crate) fn required_text(
    field: &'static str,
    value: &str,
    max: usize,
) -> Result<String, DomainError> {
    let value = value.trim();
    if value.is_empty() {
        return Err(DomainError::Required { field });
    }
    limited_text(field, value, max)
}

pub(crate) fn limited_text(
    field: &'static str,
    value: &str,
    max: usize,
) -> Result<String, DomainError> {
    let value = value.trim();
    if value.chars().count() > max {
        return Err(DomainError::TooLong { field, max });
    }
    Ok(value.to_owned())
}