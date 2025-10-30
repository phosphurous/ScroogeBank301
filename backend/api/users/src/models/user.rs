use serde::{Deserialize, Serialize};
use crate::services::user_utils::UserRole;
use paginator_actix::{PaginationQuery};

#[derive(Serialize, Deserialize)]
pub struct SignUpForm {
    pub first_name: Option<String>,
    pub last_name: Option<String>,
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
    pub groups: Vec<String>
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


#[derive(Clone, Serialize, Debug, Deserialize)]
pub struct MinUserDetails {
    pub username: String,
    pub email: String,
    pub is_enabled: bool,
}



// #[derive(Deserialize)]
// pub struct UserQuery {
//     // #[serde(flatten)]
//     pub pagination: PaginationQuery, 
//     pub role: Option<UserRole>, 
// }

// #[derive(Clone, Serialize, Debug)]
// pub struct GetUsersOutput {
//     pub users: Vec<MinUserDetails>,
//     pub next_token: String
// }



// #[derive(Clone, Serialize, Debug)]
// pub struct MinUserMap {
//     pub admin: Vec<MinUserDetails>,
//     pub agent: Vec<MinUserDetails>,
// }