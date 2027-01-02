
// define an internal error to a interface error, which can be returned to the client. This is useful for converting domain errors into a format that can be easily consumed by the frontend.
pub mod calendar;

use application::error::AppError;
use contracts::error::ErrorDto;

type CommandResult<T> = Result<T, ErrorDto>;

fn to_error(error: AppError) -> ErrorDto {
    let code = match &error {
        AppError::Domain(_) => "validation",
        AppError::NotFound(_) => "not_found",
        AppError::Storage(source) => {
            eprintln!("error de almacenamiento desde {source}");
            "storage"
        }
    };
    ErrorDto {
        code,
        message: error.to_string(),
    }
}
