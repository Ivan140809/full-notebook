// define the color type used to tell milestones apart
use serde::{Deserialize, Serialize};

use crate::shared::error::DomainError;


#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(transparent)]
pub struct Color(String);

impl Color {
    pub fn parse(value: &str) -> Result<Self, DomainError> {
        let valid = value
            .strip_prefix('#')
            .is_some_and(|hex| hex.len() == 6 && hex.chars().all(|c| c.is_ascii_hexdigit()));
        if !valid {
            return Err(DomainError::Invalid { field: "El color" });
        }
        Ok(Self(value.to_ascii_lowercase()))
    }

    pub fn as_str(&self) -> &str {
        &self.0
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn accepts_only_hex_colors() {
        assert_eq!(Color::parse("#3366FF").unwrap().as_str(), "#3366ff");
        assert!(Color::parse("azul").is_err());
        assert!(Color::parse("#36f").is_err());
    }
}
