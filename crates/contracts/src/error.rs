use serde::Serialize;

#[derive(Debug, Serialize)]
pub struct ErrorDto {
    /// `validation`, `not_found` o `storage`.
    pub code: &'static str,
    pub message: String,
}
