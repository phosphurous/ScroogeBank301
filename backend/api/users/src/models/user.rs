use derive_more::Display;
use serde::{Deserialize, Serialize};


#[derive(Serialize, Deserialize, PartialEq, Clone, Display)]
pub enum UserRole {
    #[serde(rename = "Agent")]
    Agent,
    #[serde(rename = "Admin")]
    Admin,
}
#[derive(Serialize, Deserialize)]
pub struct SignUpForm {
    pub email: String,
    pub role: UserRole
}


#[derive(Serialize, Deserialize, PartialEq)]
pub enum UserConfigStatus {
    Disabled,
    Enabled
}

#[derive(Serialize, Deserialize)]
pub struct UserConfig {
    pub email: String,
    pub status: UserConfigStatus,
}

#[derive(Clone, Serialize, Debug)]
pub struct User {
    pub username: String,
    pub user_status: Option<String>,
    pub attributes: std::collections::HashMap<String, String>,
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
