use axum::{extract::FromRequestParts, http::header::AUTHORIZATION};

use crate::{app::AppState, error::AppError};

const ADMIN_SECRET_ENV: &str = "ADMIN_SECRET_KEY";

pub struct Admin;

impl FromRequestParts<AppState> for Admin {
    type Rejection = AppError;

    async fn from_request_parts(
        parts: &mut axum::http::request::Parts,
        _state: &AppState,
    ) -> Result<Self, Self::Rejection> {
        let Some(auth) = parts.headers.get(AUTHORIZATION) else {
            return Err(AppError::MissingAuthorization);
        };

        let expected = std::env::var(ADMIN_SECRET_ENV)
            .map_err(|_| AppError::MissingEnvironmentVariable(ADMIN_SECRET_ENV))?;

        if auth.as_bytes() == expected.as_bytes() {
            Ok(Admin)
        } else {
            Err(AppError::InvalidCredentials)
        }
    }
}
