use serde::{Deserialize, Serialize};
use crate::services::user_utils::UserRole;

#[derive(Serialize, Deserialize)]
pub struct SignUpForm {
    pub email: String,
    pub role: UserRole
}

#[derive(Serialize, Deserialize)]
pub struct DisableForm {
    pub username: String,
    pub status: UserConfigStatus,
}

#[derive(Serialize, Deserialize, PartialEq)]
#[serde(rename_all = "lowercase")]
pub enum UserConfigStatus {
    Disabled,
    Enabled
}

#[derive(Clone, Serialize, Debug)]
pub struct User {
    pub username: String,
    pub user_status: Option<String>,
    pub attributes: std::collections::HashMap<String, String>,
    pub is_enabled: bool,
}

#[derive(Serialize, Deserialize)]
pub struct LoginForm {
    pub client_id: String,
    pub username: String,
    pub password: String,
    pub mfa_code: Option<String>
}

#[derive(Serialize, Deserialize)]
pub struct AuthenticatedResponse {
    pub id_token: String,
    pub access_token: String,
    pub refresh_token: String,
    pub expires_in: i32
}
